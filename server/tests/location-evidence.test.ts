import { describe, it, expect, beforeEach, vi } from 'vitest';
import { syncEventSchema } from '../src/modules/attendance/attendance.schema.js';

const mockState = {
  lastSequence: BigInt(0),
  events: [] as Array<Record<string, unknown>>,
};

vi.mock('../src/config/database.js', () => ({
  prisma: {
    employee: {
      findUnique: async () => ({
        id: 'emp-1',
        organizationId: 'org-1',
        organization: { timezone: 'Africa/Addis_Ababa' },
        branch: { id: 'br-1' },
      }),
    },
    employeeDevice: {
      findUnique: async () => ({
        id: 'dev-1',
        employeeId: 'emp-1',
        lastSequence: mockState.lastSequence,
      }),
    },
    attendanceSession: {
      findUnique: async () => null,
    },
    branchPolicyVersion: {
      findUnique: async () => ({
        id: 'pol-1',
        latitude: '9.000000',
        longitude: '38.750000',
        geofenceRadiusM: 150,
        maxGpsAccuracyM: '50',
        requireSelfie: false,
      }),
    },
    attendanceEvent: {
      findUnique: async () => null,
    },
    $transaction: async (fn: (tx: unknown) => Promise<unknown>) => {
      const tx = {
        attendanceSession: {
          create: async () => ({ id: 'sess-1', events: [] }),
        },
        attendanceEvent: {
          create: async ({ data }: { data: Record<string, unknown> }) => {
            const row = { id: `evt-${mockState.events.length + 1}`, ...data };
            mockState.events.push(row);
            return row;
          },
        },
        employeeDevice: {
          updateMany: async () => ({ count: 1 }),
        },
      };
      return fn(tx);
    },
  },
}));

vi.mock('../src/modules/attendance/context-token.service.js', () => ({
  verifyContextToken: async () => ({
    sub: 'emp-1',
    org: 'org-1',
    branch: 'br-1',
    policyVersionId: 'pol-1',
    policyHash: 'hash-1',
    scheduleVersionId: 'sched-v1',
    jti: 'jti-1',
  }),
}));

import { processSyncBatch } from '../src/modules/attendance/sync.service.js';

describe('Phase D — Location evidence & backend validation', () => {
  beforeEach(() => {
    mockState.lastSequence = BigInt(0);
    mockState.events = [];
  });

  it('rejects out-of-range coordinates in syncEventSchema', () => {
    const parsed = syncEventSchema.safeParse({
      clientEventId: '11111111-1111-4111-8111-111111111111',
      deviceSequence: 1,
      eventType: 'CLOCK_IN',
      occurredAt: '2026-11-30T08:30:00.000Z',
      latitude: 95.0,
      longitude: 38.75,
      accuracyM: 10,
      contextToken: 'ctx-1',
    });
    expect(parsed.success).toBe(false);
  });

  it('never trusts client geofenceOutcome/verificationStatus when server geofence rejects', async () => {
    const results = await processSyncBatch('emp-1', 'dev-1', 'org-1', [
      {
        clientEventId: '11111111-1111-4111-8111-111111111111',
        deviceSequence: 1,
        eventType: 'CLOCK_IN',
        occurredAt: '2026-11-30T08:30:00.000Z',
        latitude: 9.01, // >1km outside 150m geofence
        longitude: 38.75,
        accuracyM: 10,
        locationTimestamp: '2026-11-30T08:29:55.000Z',
        platform: 'ANDROID',
        mockLocationStatus: 'NOT_DETECTED',
        geofenceOutcome: 'ACCEPT',
        verificationStatus: 'PASSED',
        contextToken: 'ctx-1',
      },
    ]);

    expect(results[0].outcome).toBe('REJECTED');
    expect(results[0].reasonCode).toBe('GEOFENCE_REJECTED');
    expect(mockState.events[0].geofenceOutcome).toBe('ACCEPT');
    expect(mockState.events[0].verificationStatus).toBe('PASSED');
  });

  it('marks Android mock-location detected as LOCATION_UNCERTAIN with MOCK_LOCATION_SUSPECTED and persists metadata', async () => {
    const results = await processSyncBatch('emp-1', 'dev-1', 'org-1', [
      {
        clientEventId: '22222222-2222-4222-8222-222222222222',
        deviceSequence: 1,
        eventType: 'CLOCK_IN',
        occurredAt: '2026-11-30T08:30:00.000Z',
        latitude: 9.0,
        longitude: 38.75,
        accuracyM: 10,
        locationTimestamp: '2026-11-30T08:29:58.000Z',
        platform: 'ANDROID',
        mockLocationStatus: 'DETECTED',
        geofenceOutcome: 'ACCEPT',
        verificationStatus: 'UNCERTAIN',
        contextToken: 'ctx-1',
      },
    ]);

    expect(results[0].outcome).toBe('LOCATION_UNCERTAIN');
    expect(results[0].reasonCode).toBe('MOCK_LOCATION_SUSPECTED');
    expect(mockState.events[0].platform).toBe('ANDROID');
    expect(mockState.events[0].mockLocationStatus).toBe('DETECTED');
    expect(mockState.events[0].locationTimestamp).toBeInstanceOf(Date);
  });

  it('keeps (0,0) null-island coordinates rejected even inside schema bounds', async () => {
    const results = await processSyncBatch('emp-1', 'dev-1', 'org-1', [
      {
        clientEventId: '33333333-3333-4333-8333-333333333333',
        deviceSequence: 1,
        eventType: 'CLOCK_IN',
        occurredAt: '2026-11-30T08:30:00.000Z',
        latitude: 0,
        longitude: 0,
        accuracyM: 10,
        contextToken: 'ctx-1',
      },
    ]);

    expect(results[0].outcome).toBe('REJECTED');
    expect(results[0].reasonCode).toBe('INVALID_COORDINATES');
  });
});
