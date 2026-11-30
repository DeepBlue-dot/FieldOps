import { prisma } from '../../config/database.js';
import { haversineDistanceMeters, evaluateGeofence } from '../../utils/geo.js';
import { verifyContextToken } from './context-token.service.js';
import { validateTransition, nextState, deriveStateFromEvents } from './attendance-state-machine.js';
import { AppError, ErrorCodes } from '../../utils/errors.js';
import type { SyncEventInput } from './attendance.schema.js';
import type { AttendanceOutcome } from '../../generated/prisma/index.js';

interface SyncEventResult {
  clientEventId: string;
  deviceSequence: number;
  outcome: string;
  reasonCode?: string | null;
  eventId?: string;
}

function getWorkDate(date: Date, timezone: string): string {
  // Simple timezone-aware date using Intl
  try {
    const parts = new Intl.DateTimeFormat('en-CA', {
      timeZone: timezone,
      year: 'numeric', month: '2-digit', day: '2-digit',
    }).formatToParts(date);
    const y = parts.find((p) => p.type === 'year')?.value ?? '';
    const mo = parts.find((p) => p.type === 'month')?.value ?? '';
    const d = parts.find((p) => p.type === 'day')?.value ?? '';
    return `${y}-${mo}-${d}`;
  } catch {
    return date.toISOString().slice(0, 10);
  }
}

export async function processSyncBatch(
  employeeId: string,
  deviceId: string,
  organizationId: string,
  events: SyncEventInput[],
): Promise<SyncEventResult[]> {
  // Sort events by device sequence
  const sorted = [...events].sort((a, b) => a.deviceSequence - b.deviceSequence);

  const results: SyncEventResult[] = [];

  // Load employee context
  const employee = await prisma.employee.findUnique({
    where: { id: employeeId },
    include: { organization: { select: { timezone: true } }, branch: { select: { id: true } } },
  });
  if (!employee) throw new AppError(ErrorCodes.NOT_FOUND, 'Employee not found', 404);

  // Load device
  const device = await prisma.employeeDevice.findUnique({ where: { id: deviceId } });
  if (!device) throw new AppError(ErrorCodes.NOT_FOUND, 'Device not found', 404);

  let currentLastSequence = Number(device.lastSequence);

  for (const event of sorted) {
    const result = await processSingleEvent(
      employeeId,
      deviceId,
      organizationId,
      employee.organization.timezone,
      employee.branch.id,
      event,
      currentLastSequence,
    );

    results.push(result);

    // Advance in-memory tracker when a durable attendance outcome consumed the sequence
    if (result.outcome === 'ACCEPTED' || result.outcome === 'LOCATION_UNCERTAIN') {
      currentLastSequence = event.deviceSequence;
    }
  }

  return results;
}

async function processSingleEvent(
  employeeId: string,
  deviceId: string,
  organizationId: string,
  timezone: string,
  branchId: string,
  event: SyncEventInput,
  lastSequence: number,
): Promise<SyncEventResult> {
  const clientEventId = event.clientEventId;
  const seq = event.deviceSequence;
  const occurredAt = new Date(event.occurredAt);

  // 1. Check for duplicate by (deviceId, clientEventId)
  const existing = await prisma.attendanceEvent.findUnique({
    where: { deviceId_clientEventId: { deviceId, clientEventId } },
  });
  if (existing) {
    return { clientEventId, deviceSequence: seq, outcome: 'DUPLICATE', eventId: existing.id };
  }

  // 2. Device sequence check
  const expectedSeq = lastSequence + 1;
  if (seq < expectedSeq) {
    // Check if same sequence exists for a DIFFERENT clientEventId → reused
    const seqEvent = await prisma.attendanceEvent.findUnique({
      where: { deviceId_deviceSequence: { deviceId, deviceSequence: BigInt(seq) } },
    });
    if (seqEvent) {
      return { clientEventId, deviceSequence: seq, outcome: 'REJECTED', reasonCode: ErrorCodes.DEVICE_SEQUENCE_REUSED };
    }
    return { clientEventId, deviceSequence: seq, outcome: 'REJECTED', reasonCode: ErrorCodes.DEVICE_SEQUENCE_REUSED };
  }
  if (seq > expectedSeq) {
    return { clientEventId, deviceSequence: seq, outcome: 'REJECTED', reasonCode: ErrorCodes.WAITING_FOR_PREVIOUS_EVENT };
  }

  // 3. Verify context token
  let contextPayload;
  try {
    contextPayload = await verifyContextToken(event.contextToken, occurredAt);
  } catch (err) {
    const e = err as Error & { code?: string };
    const reasonCode = e.code === 'CONTEXT_TOKEN_INVALID_FOR_EVENT'
      ? ErrorCodes.CONTEXT_TOKEN_INVALID_FOR_EVENT
      : ErrorCodes.CONTEXT_TOKEN_INVALID;
    return { clientEventId, deviceSequence: seq, outcome: 'REJECTED', reasonCode };
  }

  const policyVersionId = contextPayload.policyVersionId;
  const scheduleVersionId = contextPayload.scheduleVersionId;

  // 4. Determine work date
  const workDate = getWorkDate(occurredAt, timezone);

  // 5. Load or create session
  let session = await prisma.attendanceSession.findUnique({
    where: { employeeId_workDate: { employeeId, workDate } },
    include: {
      events: {
        where: { outcome: { in: ['ACCEPTED', 'LOCATION_UNCERTAIN'] } },
        select: { eventType: true, occurredAt: true },
      },
    },
  });

  // Check session device lock
  if (session && session.deviceId !== deviceId) {
    return { clientEventId, deviceSequence: seq, outcome: 'REJECTED', reasonCode: ErrorCodes.SESSION_DEVICE_MISMATCH };
  }

  // 6. Determine current state
  const currentState = session ? deriveStateFromEvents(session.events) : 'NOT_STARTED';

  // 7. Validate transition
  const transitionResult = validateTransition(currentState, event.eventType as 'CLOCK_IN' | 'CLOCK_OUT' | 'BREAK_START' | 'BREAK_END');
  if (!transitionResult.valid) {
    return { clientEventId, deviceSequence: seq, outcome: 'REJECTED', reasonCode: ErrorCodes.INVALID_TRANSITION };
  }

  // 8. Load policy version for geofence
  const policyVersion = await prisma.branchPolicyVersion.findUnique({ where: { id: policyVersionId } });
  if (!policyVersion) {
    return { clientEventId, deviceSequence: seq, outcome: 'REJECTED', reasonCode: ErrorCodes.NO_ACTIVE_POLICY };
  }

  // 9. Server-authoritative location & geofence check for CLOCK_IN
  // Never trust client-reported geofenceOutcome or verificationStatus as proof.
  let outcome: AttendanceOutcome = 'ACCEPTED';
  let reasonCode: string | null = null;
  const parsedLocationTs = event.locationTimestamp ? new Date(event.locationTimestamp) : null;

  if (event.eventType === 'CLOCK_IN') {
    const lat = event.latitude;
    const lng = event.longitude;
    const acc = event.accuracyM ?? 999;

    if (
      lat == null ||
      lng == null ||
      !Number.isFinite(lat) ||
      !Number.isFinite(lng) ||
      !Number.isFinite(acc) ||
      lat < -90 ||
      lat > 90 ||
      lng < -180 ||
      lng > 180 ||
      (lat === 0 && lng === 0) ||
      acc < 0
    ) {
      outcome = 'REJECTED';
      reasonCode = ErrorCodes.INVALID_COORDINATES;
    } else if (
      parsedLocationTs != null &&
      (Number.isNaN(parsedLocationTs.getTime()) ||
        Math.abs(occurredAt.getTime() - parsedLocationTs.getTime()) > 24 * 60 * 60 * 1000)
    ) {
      outcome = 'REJECTED';
      reasonCode = ErrorCodes.STALE_LOCATION;
    } else if (acc > Number(policyVersion.maxGpsAccuracyM)) {
      outcome = 'REJECTED';
      reasonCode = ErrorCodes.MAX_ACCURACY_EXCEEDED;
    } else {
      const dist = haversineDistanceMeters(
        lat,
        lng,
        Number(policyVersion.latitude),
        Number(policyVersion.longitude),
      );
      const verdict = evaluateGeofence(dist, acc, policyVersion.geofenceRadiusM);

      if (verdict === 'REJECT') {
        outcome = 'REJECTED';
        reasonCode = ErrorCodes.GEOFENCE_REJECTED;
      } else if (verdict === 'UNCERTAIN') {
        outcome = 'LOCATION_UNCERTAIN';
        reasonCode = ErrorCodes.LOCATION_UNCERTAIN;
      } else if (event.mockLocationStatus === 'DETECTED') {
        outcome = 'LOCATION_UNCERTAIN';
        reasonCode = ErrorCodes.MOCK_LOCATION_SUSPECTED;
      } else if (event.verificationStatus === 'UNCERTAIN') {
        outcome = 'LOCATION_UNCERTAIN';
        reasonCode = ErrorCodes.LOCATION_UNCERTAIN;
      }
    }
  }

  // 10. Persist — in an atomic transaction (event + session + device sequence)
  const nextSessState = nextState(currentState, event.eventType as 'CLOCK_IN' | 'CLOCK_OUT' | 'BREAK_START' | 'BREAK_END');
  const consumesSequence = outcome === 'ACCEPTED' || outcome === 'LOCATION_UNCERTAIN';

  const savedEvent = await prisma.$transaction(async (tx) => {
    // Create or update session
    if (!session) {
      session = await tx.attendanceSession.create({
        data: {
          organizationId,
          employeeId,
          branchId,
          workDate,
          deviceId,
          status: nextSessState === 'COMPLETED' ? 'COMPLETED' : 'IN_PROGRESS',
          clockInAt: event.eventType === 'CLOCK_IN' ? occurredAt : null,
        },
        include: {
          events: {
            where: { outcome: { in: ['ACCEPTED', 'LOCATION_UNCERTAIN'] } },
            select: { eventType: true, occurredAt: true },
          },
        },
      });
    } else {
      session = await tx.attendanceSession.update({
        where: { id: session.id },
        data: {
          status: nextSessState === 'COMPLETED' ? 'COMPLETED' : 'IN_PROGRESS',
          ...(event.eventType === 'CLOCK_IN' && { clockInAt: occurredAt }),
          ...(event.eventType === 'CLOCK_OUT' && { clockOutAt: occurredAt }),
        },
        include: {
          events: {
            where: { outcome: { in: ['ACCEPTED', 'LOCATION_UNCERTAIN'] } },
            select: { eventType: true, occurredAt: true },
          },
        },
      });
    }

    // Create event
    const createdEvent = await tx.attendanceEvent.create({
      data: {
        employeeId,
        branchId,
        sessionId: session!.id,
        deviceId,
        clientEventId,
        deviceSequence: BigInt(seq),
        eventType: event.eventType,
        occurredAt,
        latitude: event.latitude ?? null,
        longitude: event.longitude ?? null,
        accuracyM: event.accuracyM ?? null,
        locationTimestamp: parsedLocationTs,
        platform: event.platform ?? null,
        mockLocationStatus: event.mockLocationStatus ?? null,
        geofenceOutcome: event.geofenceOutcome ?? null,
        verificationStatus: event.verificationStatus ?? null,
        branchPolicyVersionId: policyVersionId,
        scheduleVersionId: scheduleVersionId ?? null,
        contextTokenJti: null,
        outcome,
        reasonCode,
      },
    });

    if (consumesSequence) {
      const updated = await tx.employeeDevice.updateMany({
        where: { id: deviceId, lastSequence: BigInt(lastSequence) },
        data: { lastSequence: BigInt(seq), lastSeenAt: new Date() },
      });
      if (updated.count !== 1) {
        throw new AppError(
          ErrorCodes.WAITING_FOR_PREVIOUS_EVENT,
          'Concurrent device sequence update detected',
          409,
        );
      }
    }

    return createdEvent;
  });

  return {
    clientEventId,
    deviceSequence: seq,
    outcome,
    reasonCode,
    eventId: savedEvent.id,
  };
}
