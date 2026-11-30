import { describe, it, expect, beforeEach, vi } from 'vitest';

// Stateful in-memory DB simulation with transactional rollback
interface MockDevice {
  id: string;
  employeeId: string;
  lastSequence: bigint;
  lastSeenAt: Date;
}

interface MockSession {
  id: string;
  organizationId: string;
  employeeId: string;
  branchId: string;
  workDate: string;
  deviceId: string;
  status: string;
  clockInAt: Date | null;
  clockOutAt: Date | null;
}

interface MockEvent {
  id: string;
  employeeId: string;
  branchId: string;
  sessionId: string;
  deviceId: string;
  clientEventId: string;
  deviceSequence: bigint;
  eventType: string;
  occurredAt: Date;
  outcome: string;
  reasonCode: string | null;
}

const state = {
  device: {
    id: 'dev-1',
    employeeId: 'emp-1',
    lastSequence: BigInt(0),
    lastSeenAt: new Date('2026-11-30T08:00:00Z'),
  } as MockDevice,
  sessions: [] as MockSession[],
  events: [] as MockEvent[],
  failDeviceUpdate: false,
};

function makeTxClient(
  draftSessions: MockSession[],
  draftEvents: MockEvent[],
  draftDevice: MockDevice,
) {
  return {
    attendanceSession: {
      create: async ({ data }: { data: Omit<MockSession, 'id' | 'clockOutAt'> }) => {
        const created: MockSession = {
          id: `sess-${draftSessions.length + 1}`,
          organizationId: data.organizationId,
          employeeId: data.employeeId,
          branchId: data.branchId,
          workDate: data.workDate,
          deviceId: data.deviceId,
          status: data.status,
          clockInAt: data.clockInAt ?? null,
          clockOutAt: null,
        };
        draftSessions.push(created);
        return { ...created, events: [] };
      },
      update: async ({
        where,
        data,
      }: {
        where: { id: string };
        data: Partial<MockSession>;
      }) => {
        const found = draftSessions.find((s) => s.id === where.id);
        if (!found) throw new Error('Session not found');
        Object.assign(found, data);
        const sessEvents = draftEvents
          .filter(
            (e) =>
              e.sessionId === found.id &&
              (e.outcome === 'ACCEPTED' || e.outcome === 'LOCATION_UNCERTAIN'),
          )
          .map((e) => ({ eventType: e.eventType, occurredAt: e.occurredAt }));
        return { ...found, events: sessEvents };
      },
    },
    attendanceEvent: {
      create: async ({ data }: { data: Omit<MockEvent, 'id'> }) => {
        const created: MockEvent = {
          ...data,
          id: `evt-${draftEvents.length + 1}`,
        };
        draftEvents.push(created);
        return created;
      },
    },
    employeeDevice: {
      updateMany: async ({
        where,
        data,
      }: {
        where: { id: string; lastSequence: bigint };
        data: { lastSequence: bigint; lastSeenAt: Date };
      }) => {
        if (state.failDeviceUpdate) {
          throw new Error('Simulated DB failure updating employeeDevice');
        }
        if (
          draftDevice.id === where.id &&
          draftDevice.lastSequence === where.lastSequence
        ) {
          draftDevice.lastSequence = data.lastSequence;
          draftDevice.lastSeenAt = data.lastSeenAt;
          return { count: 1 };
        }
        return { count: 0 };
      },
    },
  };
}

vi.mock('../src/config/database.js', () => ({
  prisma: {
    employee: {
      findUnique: async ({ where }: { where: { id: string } }) =>
        where.id === 'emp-1'
          ? {
              id: 'emp-1',
              organization: { timezone: 'UTC' },
              branch: { id: 'br-1' },
            }
          : null,
    },
    employeeDevice: {
      findUnique: async ({ where }: { where: { id: string } }) =>
        where.id === state.device.id ? { ...state.device } : null,
    },
    branchPolicyVersion: {
      findUnique: async ({ where }: { where: { id: string } }) =>
        where.id === 'pol-1'
          ? {
              id: 'pol-1',
              latitude: 9.0,
              longitude: 38.7,
              geofenceRadiusM: 150,
              maxGpsAccuracyM: 50,
            }
          : null,
    },
    attendanceEvent: {
      findUnique: async ({
        where,
      }: {
        where: {
          deviceId_clientEventId?: { deviceId: string; clientEventId: string };
          deviceId_deviceSequence?: { deviceId: string; deviceSequence: bigint };
        };
      }) => {
        if (where.deviceId_clientEventId) {
          const { deviceId, clientEventId } = where.deviceId_clientEventId;
          return (
            state.events.find(
              (e) => e.deviceId === deviceId && e.clientEventId === clientEventId,
            ) ?? null
          );
        }
        if (where.deviceId_deviceSequence) {
          const { deviceId, deviceSequence } = where.deviceId_deviceSequence;
          return (
            state.events.find(
              (e) =>
                e.deviceId === deviceId && e.deviceSequence === deviceSequence,
            ) ?? null
          );
        }
        return null;
      },
    },
    attendanceSession: {
      findUnique: async ({
        where,
      }: {
        where: { employeeId_workDate: { employeeId: string; workDate: string } };
      }) => {
        const found = state.sessions.find(
          (s) =>
            s.employeeId === where.employeeId_workDate.employeeId &&
            s.workDate === where.employeeId_workDate.workDate,
        );
        if (!found) return null;
        const sessEvents = state.events
          .filter(
            (e) =>
              e.sessionId === found.id &&
              (e.outcome === 'ACCEPTED' || e.outcome === 'LOCATION_UNCERTAIN'),
          )
          .map((e) => ({ eventType: e.eventType, occurredAt: e.occurredAt }));
        return { ...found, events: sessEvents };
      },
    },
    $transaction: async <T>(
      fn: (tx: ReturnType<typeof makeTxClient>) => Promise<T>,
    ): Promise<T> => {
      // Snapshot for atomic rollback on error
      const draftSessions = state.sessions.map((s) => ({ ...s }));
      const draftEvents = state.events.map((e) => ({ ...e }));
      const draftDevice = { ...state.device };

      const tx = makeTxClient(draftSessions, draftEvents, draftDevice);
      const result = await fn(tx);

      // Commit only if fn resolves
      state.sessions = draftSessions;
      state.events = draftEvents;
      state.device = draftDevice;
      return result;
    },
  },
}));

vi.mock('../src/modules/attendance/context-token.service.js', () => ({
  verifyContextToken: async () => ({
    policyVersionId: 'pol-1',
    scheduleVersionId: 'sched-1',
  }),
}));

import { processSyncBatch } from '../src/modules/attendance/sync.service.js';

describe('processSyncBatch deviceSequence & LOCATION_UNCERTAIN', () => {
  beforeEach(() => {
    state.device = {
      id: 'dev-1',
      employeeId: 'emp-1',
      lastSequence: BigInt(0),
      lastSeenAt: new Date('2026-11-30T08:00:00Z'),
    };
    state.sessions = [];
    state.events = [];
    state.failDeviceUpdate = false;
  });

  // Coordinates: branch is (9.0, 38.7), radius 150m.
  // (9.0012, 38.7) is ~133m away; with accuracyM=30m -> d+acc=163 > 150 and d-acc=103 <= 150 => UNCERTAIN.
  const acceptedLoc = { latitude: 9.0, longitude: 38.7, accuracyM: 10 };
  const uncertainLoc = { latitude: 9.0012, longitude: 38.7, accuracyM: 30 };

  it('Test A: Normal acceptance advances lastSequence to 1', async () => {
    const results = await processSyncBatch('emp-1', 'dev-1', 'org-1', [
      {
        clientEventId: '00000000-0000-4000-8000-000000000001',
        deviceSequence: 1,
        eventType: 'CLOCK_IN',
        occurredAt: '2026-11-30T08:00:00Z',
        ...acceptedLoc,
        contextToken: 'ctx',
      },
    ]);

    expect(results[0].outcome).toBe('ACCEPTED');
    expect(state.device.lastSequence).toBe(BigInt(1));
    expect(state.events).toHaveLength(1);
  });

  it('Test B & C: LOCATION_UNCERTAIN persists outcome, advances lastSequence to 2, and seq 3 succeeds', async () => {
    // Sequence 1: CLOCK_IN -> ACCEPTED
    await processSyncBatch('emp-1', 'dev-1', 'org-1', [
      {
        clientEventId: '00000000-0000-4000-8000-000000000001',
        deviceSequence: 1,
        eventType: 'CLOCK_IN',
        occurredAt: '2026-11-30T08:00:00Z',
        ...acceptedLoc,
        contextToken: 'ctx',
      },
    ]);
    expect(state.device.lastSequence).toBe(BigInt(1));

    // Sequence 2 on next day: CLOCK_IN with uncertain GPS -> LOCATION_UNCERTAIN
    const resB = await processSyncBatch('emp-1', 'dev-1', 'org-1', [
      {
        clientEventId: '00000000-0000-4000-8000-000000000002',
        deviceSequence: 2,
        eventType: 'CLOCK_IN',
        occurredAt: '2026-12-01T08:00:00Z',
        ...uncertainLoc,
        contextToken: 'ctx',
      },
    ]);

    expect(resB[0].outcome).toBe('LOCATION_UNCERTAIN');
    expect(resB[0].reasonCode).toBe('LOCATION_UNCERTAIN');
    expect(state.device.lastSequence).toBe(BigInt(2));
    const persisted2 = state.events.find(
      (e) => e.clientEventId === '00000000-0000-4000-8000-000000000002',
    );
    expect(persisted2?.outcome).toBe('LOCATION_UNCERTAIN');
    expect(persisted2?.reasonCode).toBe('LOCATION_UNCERTAIN');

    // Test C: Sequence 3 (CLOCK_OUT) immediately after uncertain seq 2 -> ACCEPTED (not WAITING_FOR_PREVIOUS_EVENT)
    const resC = await processSyncBatch('emp-1', 'dev-1', 'org-1', [
      {
        clientEventId: '00000000-0000-4000-8000-000000000003',
        deviceSequence: 3,
        eventType: 'CLOCK_OUT',
        occurredAt: '2026-12-01T17:00:00Z',
        ...acceptedLoc,
        contextToken: 'ctx',
      },
    ]);

    expect(resC[0].outcome).toBe('ACCEPTED');
    expect(state.device.lastSequence).toBe(BigInt(3));
  });

  it('Test D: Duplicate uncertain event returns DUPLICATE without creating duplicate or advancing sequence', async () => {
    await processSyncBatch('emp-1', 'dev-1', 'org-1', [
      {
        clientEventId: '00000000-0000-4000-8000-000000000001',
        deviceSequence: 1,
        eventType: 'CLOCK_IN',
        occurredAt: '2026-11-30T08:00:00Z',
        ...uncertainLoc,
        contextToken: 'ctx',
      },
    ]);
    expect(state.device.lastSequence).toBe(BigInt(1));
    expect(state.events).toHaveLength(1);

    const dup = await processSyncBatch('emp-1', 'dev-1', 'org-1', [
      {
        clientEventId: '00000000-0000-4000-8000-000000000001',
        deviceSequence: 1,
        eventType: 'CLOCK_IN',
        occurredAt: '2026-11-30T08:00:00Z',
        ...uncertainLoc,
        contextToken: 'ctx',
      },
    ]);

    expect(dup[0].outcome).toBe('DUPLICATE');
    expect(state.events).toHaveLength(1);
    expect(state.device.lastSequence).toBe(BigInt(1));
  });

  it('Test E: Out-of-order event returns WAITING_FOR_PREVIOUS_EVENT and leaves lastSequence unchanged', async () => {
    state.device.lastSequence = BigInt(2);

    const res = await processSyncBatch('emp-1', 'dev-1', 'org-1', [
      {
        clientEventId: '00000000-0000-4000-8000-000000000004',
        deviceSequence: 4,
        eventType: 'CLOCK_IN',
        occurredAt: '2026-11-30T08:00:00Z',
        ...acceptedLoc,
        contextToken: 'ctx',
      },
    ]);

    expect(res[0].outcome).toBe('REJECTED');
    expect(res[0].reasonCode).toBe('WAITING_FOR_PREVIOUS_EVENT');
    expect(state.device.lastSequence).toBe(BigInt(2));
    expect(state.events).toHaveLength(0);
  });

  it('Test F: Permanent rejection (invalid transition) returns REJECTED and does not advance lastSequence', async () => {
    const res = await processSyncBatch('emp-1', 'dev-1', 'org-1', [
      {
        clientEventId: '00000000-0000-4000-8000-000000000001',
        deviceSequence: 1,
        eventType: 'CLOCK_OUT',
        occurredAt: '2026-11-30T08:00:00Z',
        ...acceptedLoc,
        contextToken: 'ctx',
      },
    ]);

    expect(res[0].outcome).toBe('REJECTED');
    expect(res[0].reasonCode).toBe('INVALID_TRANSITION');
    expect(state.device.lastSequence).toBe(BigInt(0));
  });

  it('Test G: Transaction failure rolls back event, session, and lastSequence atomically', async () => {
    state.failDeviceUpdate = true;

    await expect(
      processSyncBatch('emp-1', 'dev-1', 'org-1', [
        {
          clientEventId: '00000000-0000-4000-8000-000000000001',
          deviceSequence: 1,
          eventType: 'CLOCK_IN',
          occurredAt: '2026-11-30T08:00:00Z',
          ...uncertainLoc,
          contextToken: 'ctx',
        },
      ]),
    ).rejects.toThrow('Simulated DB failure');

    expect(state.events).toHaveLength(0);
    expect(state.sessions).toHaveLength(0);
    expect(state.device.lastSequence).toBe(BigInt(0));
  });
});
