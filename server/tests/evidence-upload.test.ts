import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest';
import fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import request from 'supertest';
import { signAccessToken } from '../src/utils/jwt.js';
import { LocalPrivateEvidenceStorage } from '../src/modules/attendance/evidence-storage.service.js';

const mockDb = {
  events: [] as Array<{
    id: string;
    deviceId: string;
    employeeId: string;
    clientEventId: string;
    occurredAt: Date;
    employee: { id: string; organizationId: string };
    evidence: {
      id: string;
      eventId: string;
      employeeId: string;
      clientEventId: string;
      storageKey: string;
      mimeType: string;
      sizeBytes: number;
      sha256: string;
    } | null;
  }>,
};

vi.mock('../src/config/database.js', () => ({
  prisma: {
    $queryRaw: async () => [{ '?column?': 1 }],
    attendanceEvent: {
      findMany: async ({
        where,
        include,
      }: {
        where: { clientEventId: string };
        include?: { evidence?: boolean };
      }) =>
        mockDb.events
          .filter((e) => e.clientEventId === where.clientEventId)
          .map((e) => ({
            ...e,
            ...(include?.evidence ? { evidence: e.evidence } : {}),
          })),
    },
    attendanceEvidence: {
      findUnique: async ({ where }: { where: { eventId: string } }) =>
        mockDb.events.find((e) => e.id === where.eventId)?.evidence ?? null,
      create: async ({ data }: { data: Record<string, unknown> }) => {
        const event = mockDb.events.find((e) => e.id === data.eventId);
        const created = {
          id: `evd-${mockDb.events.length}`,
          eventId: data.eventId as string,
          employeeId: data.employeeId as string,
          clientEventId: data.clientEventId as string,
          storageKey: data.storageKey as string,
          mimeType: data.mimeType as string,
          sizeBytes: data.sizeBytes as number,
          sha256: data.sha256 as string,
        };
        if (event) event.evidence = created;
        return created;
      },
    },
  },
}));

import { app } from '../src/app.js';

// Minimal valid JPEG header + EOI marker bytes for upload validation tests
const SAMPLE_JPEG = Buffer.from([
  0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46, 0x49, 0x46, 0x00, 0x01, 0xff, 0xd9,
]);

describe('Phase G — Backend selfie evidence upload & access control', () => {
  let tmpDir: string;
  let origEnvDir: string | undefined;
  let tokenEmpA: string;
  let tokenEmpB: string;
  const eventUuid = '11111111-1111-4111-8111-111111111111';

  beforeEach(async () => {
    tmpDir = await fs.mkdtemp(path.join(os.tmpdir(), 'fieldops-evidence-srv-'));
    origEnvDir = process.env.EVIDENCE_STORAGE_DIR;
    process.env.EVIDENCE_STORAGE_DIR = tmpDir;
    mockDb.events = [
      {
        id: 'evt-server-1',
        deviceId: 'dev-1',
        employeeId: 'emp-A',
        clientEventId: eventUuid,
        occurredAt: new Date('2026-11-30T08:30:00Z'),
        employee: { id: 'emp-A', organizationId: 'org-1' },
        evidence: null,
      },
    ];
    tokenEmpA = await signAccessToken({ sub: 'emp-A', org: 'org-1', sid: 's1', did: 'dev-1' });
    tokenEmpB = await signAccessToken({ sub: 'emp-B', org: 'org-1', sid: 's2', did: 'dev-2' });
  });

  afterEach(async () => {
    process.env.EVIDENCE_STORAGE_DIR = origEnvDir;
    await fs.rm(tmpDir, { recursive: true, force: true });
  });

  it('38 & 36b. Uploads valid JPEG, generates private UUID path, and keeps duplicates idempotent', async () => {
    const res1 = await request(app)
      .post(`/api/v1/attendance/events/${eventUuid}/evidence`)
      .set('Authorization', `Bearer ${tokenEmpA}`)
      .set('Content-Type', 'image/jpeg')
      .set('X-Captured-At', '2026-11-30T08:30:00Z')
      .send(SAMPLE_JPEG);

    expect(res1.status).toBe(201);
    expect(res1.body.data.duplicate).toBe(false);
    expect(res1.body.data.clientEventId).toBe(eventUuid);
    expect(mockDb.events[0].evidence).not.toBeNull();
    expect(mockDb.events[0].evidence!.storageKey).toMatch(/^org-1\/emp-A\/[0-9a-f-]+\.jpg$/);

    // Duplicate retry returns 200 idempotently without storing another record
    const res2 = await request(app)
      .post(`/api/v1/attendance/events/${eventUuid}/evidence`)
      .set('Authorization', `Bearer ${tokenEmpA}`)
      .set('Content-Type', 'image/jpeg')
      .send(SAMPLE_JPEG);

    expect(res2.status).toBe(200);
    expect(res2.body.data.duplicate).toBe(true);
    expect(res2.body.data.evidenceId).toBe(res1.body.data.evidenceId);
  });

  it('39. Rejects invalid MIME types and spoofed non-JPEG payloads', async () => {
    const resTextMime = await request(app)
      .post(`/api/v1/attendance/events/${eventUuid}/evidence`)
      .set('Authorization', `Bearer ${tokenEmpA}`)
      .set('Content-Type', 'text/plain')
      .send(Buffer.from('not an image'));
    expect(resTextMime.status).toBe(400);
    expect(resTextMime.body.error.code).toBe('INVALID_FILE_TYPE');

    // Spoofed JPEG content-type with non-JPEG magic bytes
    const resSpoofed = await request(app)
      .post(`/api/v1/attendance/events/${eventUuid}/evidence`)
      .set('Authorization', `Bearer ${tokenEmpA}`)
      .set('Content-Type', 'image/jpeg')
      .send(Buffer.from('<script>alert(1)</script>'));
    expect(resSpoofed.status).toBe(400);
    expect(resSpoofed.body.error.code).toBe('INVALID_FILE_TYPE');
  });

  it('35 & 40. Rejects unauthenticated and cross-employee upload/download attempts', async () => {
    // Unauthenticated upload rejected
    const unauth = await request(app)
      .post(`/api/v1/attendance/events/${eventUuid}/evidence`)
      .set('Content-Type', 'image/jpeg')
      .send(SAMPLE_JPEG);
    expect(unauth.status).toBe(401);

    // Cross-employee upload rejected with 403
    const crossUpload = await request(app)
      .post(`/api/v1/attendance/events/${eventUuid}/evidence`)
      .set('Authorization', `Bearer ${tokenEmpB}`)
      .set('Content-Type', 'image/jpeg')
      .send(SAMPLE_JPEG);
    expect(crossUpload.status).toBe(403);

    // Owner uploads legitimately
    await request(app)
      .post(`/api/v1/attendance/events/${eventUuid}/evidence`)
      .set('Authorization', `Bearer ${tokenEmpA}`)
      .set('Content-Type', 'image/jpeg')
      .send(SAMPLE_JPEG)
      .expect(201);

    // Unauthenticated GET rejected
    const unauthGet = await request(app)
      .get(`/api/v1/attendance/events/${eventUuid}/evidence`);
    expect(unauthGet.status).toBe(401);

    // Cross-employee GET rejected with 403
    const crossGet = await request(app)
      .get(`/api/v1/attendance/events/${eventUuid}/evidence`)
      .set('Authorization', `Bearer ${tokenEmpB}`);
    expect(crossGet.status).toBe(403);
  });

  it('LocalPrivateEvidenceStorage rejects path traversal attempts', async () => {
    const storage = new LocalPrivateEvidenceStorage(tmpDir);
    await expect(storage.read('../../etc/passwd')).rejects.toThrow();
  });

  it('Resolves owned event deterministically even when another device created a colliding clientEventId', async () => {
    mockDb.events.unshift({
      id: 'evt-other-dev',
      deviceId: 'dev-2',
      employeeId: 'emp-B',
      clientEventId: eventUuid,
      occurredAt: new Date('2026-11-30T08:20:00Z'),
      employee: { id: 'emp-B', organizationId: 'org-1' },
      evidence: null,
    });

    const res = await request(app)
      .post(`/api/v1/attendance/events/${eventUuid}/evidence`)
      .set('Authorization', `Bearer ${tokenEmpA}`)
      .set('Content-Type', 'image/jpeg')
      .send(SAMPLE_JPEG);

    expect(res.status).toBe(201);
    expect(res.body.data.eventId).toBe('evt-server-1');
    expect(mockDb.events[0].evidence).toBeNull();
    expect(mockDb.events[1].evidence).not.toBeNull();
  });
});
