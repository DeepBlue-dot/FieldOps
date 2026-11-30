import type { Request, Response, NextFunction } from 'express';
import type { AuthenticatedRequest } from '../../middleware/authenticate.js';
import { prisma } from '../../config/database.js';
import { issueContextToken } from './context-token.service.js';
import { processSyncBatch } from './sync.service.js';
import { syncSchema, historyQuerySchema } from './attendance.schema.js';
import { uploadAttendanceEvidence, getOwnedAttendanceEvidence } from './evidence.service.js';
import { AppError, ErrorCodes } from '../../utils/errors.js';
import { deriveStateFromEvents, computeSessionDurations } from './attendance-state-machine.js';

function getWorkDate(date: Date, timezone: string): string {
  try {
    const parts = new Intl.DateTimeFormat('en-CA', {
      timeZone: timezone, year: 'numeric', month: '2-digit', day: '2-digit',
    }).formatToParts(date);
    const y = parts.find((p) => p.type === 'year')?.value ?? '';
    const mo = parts.find((p) => p.type === 'month')?.value ?? '';
    const d = parts.find((p) => p.type === 'day')?.value ?? '';
    return `${y}-${mo}-${d}`;
  } catch {
    return date.toISOString().slice(0, 10);
  }
}

export async function getContext(req: Request, res: Response, next: NextFunction) {
  try {
    const { employeeId } = req as AuthenticatedRequest;
    const result = await issueContextToken(employeeId);
    res.json({ data: result });
  } catch (err) { next(err); }
}

export async function syncEvents(req: Request, res: Response, next: NextFunction) {
  try {
    const { employeeId, deviceId, organizationId } = req as AuthenticatedRequest;
    const { events } = syncSchema.parse(req.body);
    const results = await processSyncBatch(employeeId, deviceId, organizationId, events);
    res.json({ data: { results } });
  } catch (err) { next(err); }
}

export async function getToday(req: Request, res: Response, next: NextFunction) {
  try {
    const { employeeId } = req as AuthenticatedRequest;

    const employee = await prisma.employee.findUnique({
      where: { id: employeeId },
      include: { organization: { select: { timezone: true } } },
    });
    if (!employee) throw new AppError(ErrorCodes.NOT_FOUND, 'Employee not found', 404);

    const workDate = getWorkDate(new Date(), employee.organization.timezone);

    const session = await prisma.attendanceSession.findUnique({
      where: { employeeId_workDate: { employeeId, workDate } },
      include: {
        events: {
          orderBy: { occurredAt: 'asc' },
          select: { id: true, eventType: true, occurredAt: true, outcome: true, reasonCode: true },
        },
      },
    });

    const acceptedEvents = session?.events.filter((e) => e.outcome === 'ACCEPTED' || e.outcome === 'LOCATION_UNCERTAIN') ?? [];
    const state = deriveStateFromEvents(acceptedEvents);
    const { workingSeconds, breakSeconds } = computeSessionDurations(acceptedEvents);

    res.json({
      data: {
        workDate,
        sessionStatus: session?.status ?? 'NOT_STARTED',
        currentState: state,
        clockInAt: session?.clockInAt ?? null,
        clockOutAt: session?.clockOutAt ?? null,
        workingSeconds,
        breakSeconds,
        events: session?.events ?? [],
      },
    });
  } catch (err) { next(err); }
}

export async function getHistory(req: Request, res: Response, next: NextFunction) {
  try {
    const { employeeId } = req as AuthenticatedRequest;
    const query = historyQuerySchema.parse(req.query);
    const { from, to, limit, cursor } = query;

    const fromDate = from ?? new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString().slice(0, 10);
    const toDate = to ?? new Date().toISOString().slice(0, 10);

    const sessions = await prisma.attendanceSession.findMany({
      where: {
        employeeId,
        workDate: { gte: fromDate, lte: toDate },
        ...(cursor ? { workDate: { lt: cursor, gte: fromDate } } : {}),
      },
      orderBy: { workDate: 'desc' },
      take: limit + 1,
      include: {
        events: {
          orderBy: { occurredAt: 'asc' },
          select: { id: true, eventType: true, occurredAt: true, outcome: true, reasonCode: true },
        },
      },
    });

    const hasMore = sessions.length > limit;
    const items = hasMore ? sessions.slice(0, limit) : sessions;
    const nextCursor = hasMore ? items[items.length - 1]?.workDate : null;

    res.json({
      data: {
        sessions: items.map((s) => {
          const accepted = s.events.filter((e) => e.outcome === 'ACCEPTED' || e.outcome === 'LOCATION_UNCERTAIN');
          const { workingSeconds, breakSeconds } = computeSessionDurations(accepted);
          return {
            id: s.id,
            workDate: s.workDate,
            status: s.status,
            clockInAt: s.clockInAt,
            clockOutAt: s.clockOutAt,
            workingSeconds,
            breakSeconds,
            eventCount: s.events.length,
          };
        }),
        pagination: { hasMore, nextCursor },
      },
    });
  } catch (err) { next(err); }
}

export async function uploadEvidence(req: Request, res: Response, next: NextFunction) {
  try {
    const { employeeId, organizationId, deviceId } = req as AuthenticatedRequest;
    const clientEventId = String(req.params.clientEventId ?? '');
    const body = Buffer.isBuffer(req.body) ? req.body : Buffer.alloc(0);
    const result = await uploadAttendanceEvidence({
      employeeId,
      organizationId,
      deviceId,
      clientEventId,
      contentType: req.headers['content-type'],
      capturedAtHeader: typeof req.headers['x-captured-at'] === 'string'
        ? req.headers['x-captured-at']
        : undefined,
      body,
    });
    res.status(result.duplicate ? 200 : 201).json({ data: result });
  } catch (err) { next(err); }
}

export async function getEvidence(req: Request, res: Response, next: NextFunction) {
  try {
    const { employeeId, organizationId } = req as AuthenticatedRequest;
    const clientEventId = String(req.params.clientEventId ?? '');
    const evidence = await getOwnedAttendanceEvidence({
      employeeId,
      organizationId,
      clientEventId,
    });
    res.setHeader('Content-Type', evidence.mimeType);
    res.setHeader('Cache-Control', 'no-store');
    res.setHeader('X-Content-Type-Options', 'nosniff');
    res.send(evidence.data);
  } catch (err) { next(err); }
}
