import { createHash } from 'node:crypto';
import { prisma } from '../../config/database.js';
import { AppError, ErrorCodes } from '../../utils/errors.js';
import { defaultEvidenceStorage, type EvidenceStorageProvider } from './evidence-storage.service.js';

export const MAX_EVIDENCE_BYTES = 2 * 1024 * 1024; // 2 MB

const ALLOWED_MIME_EXTENSIONS: Record<string, string> = {
  'image/jpeg': 'jpg',
  'image/png': 'png',
};

const UUID_REGEX = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export function detectImageMimeFromMagicBytes(buf: Buffer): 'image/jpeg' | 'image/png' | null {
  if (buf.length >= 3 && buf[0] === 0xff && buf[1] === 0xd8 && buf[2] === 0xff) {
    return 'image/jpeg';
  }
  if (
    buf.length >= 8 &&
    buf[0] === 0x89 &&
    buf[1] === 0x50 &&
    buf[2] === 0x4e &&
    buf[3] === 0x47 &&
    buf[4] === 0x0d &&
    buf[5] === 0x0a &&
    buf[6] === 0x1a &&
    buf[7] === 0x0a
  ) {
    return 'image/png';
  }
  return null;
}

export interface UploadEvidenceResult {
  evidenceId: string;
  clientEventId: string;
  eventId: string;
  mimeType: string;
  sizeBytes: number;
  sha256: string;
  duplicate: boolean;
}

async function resolveOwnedEvent(params: {
  clientEventId: string;
  employeeId: string;
  organizationId: string;
  deviceId?: string;
  includeEvidence?: boolean;
}) {
  if (!UUID_REGEX.test(params.clientEventId)) {
    throw new AppError(ErrorCodes.VALIDATION_ERROR, 'clientEventId must be a valid UUID', 400);
  }

  // Schema enforces @@unique([deviceId, clientEventId]), so query all matches
  // for this clientEventId and deterministically resolve the caller's owned event.
  const matches = await prisma.attendanceEvent.findMany({
    where: { clientEventId: params.clientEventId },
    include: {
      employee: { select: { id: true, organizationId: true } },
      evidence: params.includeEvidence ? true : false,
    },
  });

  if (matches.length === 0) {
    throw new AppError(ErrorCodes.NOT_FOUND, 'Attendance event not found', 404);
  }

  const owned =
    (params.deviceId
      ? matches.find(
          (e) =>
            e.deviceId === params.deviceId &&
            e.employeeId === params.employeeId &&
            e.employee.organizationId === params.organizationId,
        )
      : undefined) ??
    matches.find(
      (e) =>
        e.employeeId === params.employeeId &&
        e.employee.organizationId === params.organizationId,
    );

  if (!owned) {
    throw new AppError(
      ErrorCodes.FORBIDDEN,
      'You do not have permission to access evidence for this attendance event',
      403,
    );
  }

  return owned;
}

export async function uploadAttendanceEvidence(params: {
  employeeId: string;
  organizationId: string;
  deviceId: string;
  clientEventId: string;
  contentType?: string;
  capturedAtHeader?: string;
  body: Buffer;
  storage?: EvidenceStorageProvider;
}): Promise<UploadEvidenceResult> {
  const storage = params.storage ?? defaultEvidenceStorage;

  if (!UUID_REGEX.test(params.clientEventId)) {
    throw new AppError(ErrorCodes.VALIDATION_ERROR, 'clientEventId must be a valid UUID', 400);
  }

  if (!Buffer.isBuffer(params.body) || params.body.length === 0) {
    throw new AppError(ErrorCodes.BAD_REQUEST, 'Empty evidence payload', 400);
  }

  if (params.body.length > MAX_EVIDENCE_BYTES) {
    throw new AppError(
      ErrorCodes.FILE_TOO_LARGE,
      `Evidence exceeds maximum size of ${MAX_EVIDENCE_BYTES} bytes`,
      413,
    );
  }

  const normalizedMime = params.contentType?.split(';')[0]?.trim().toLowerCase() ?? '';
  const ext = ALLOWED_MIME_EXTENSIONS[normalizedMime];
  const magicMime = detectImageMimeFromMagicBytes(params.body);

  if (!ext || !magicMime || magicMime !== normalizedMime) {
    throw new AppError(
      ErrorCodes.INVALID_FILE_TYPE,
      'Evidence must be a valid JPEG or PNG image',
      400,
    );
  }

  const event = await resolveOwnedEvent({
    clientEventId: params.clientEventId,
    employeeId: params.employeeId,
    organizationId: params.organizationId,
    deviceId: params.deviceId,
  });

  // Idempotency check: prevent duplicate evidence storage for the same event.
  const existing = await prisma.attendanceEvidence.findUnique({
    where: { eventId: event.id },
  });
  if (existing) {
    return {
      evidenceId: existing.id,
      clientEventId: params.clientEventId,
      eventId: event.id,
      mimeType: existing.mimeType,
      sizeBytes: existing.sizeBytes,
      sha256: existing.sha256,
      duplicate: true,
    };
  }

  const capturedAt = params.capturedAtHeader ? new Date(params.capturedAtHeader) : event.occurredAt;
  if (Number.isNaN(capturedAt.getTime())) {
    throw new AppError(ErrorCodes.VALIDATION_ERROR, 'Invalid X-Captured-At timestamp', 400);
  }

  const sha256 = createHash('sha256').update(params.body).digest('hex');
  const storageKey = await storage.save({
    organizationId: params.organizationId,
    employeeId: params.employeeId,
    extension: ext,
    data: params.body,
  });

  try {
    const created = await prisma.attendanceEvidence.create({
      data: {
        organizationId: params.organizationId,
        employeeId: params.employeeId,
        eventId: event.id,
        clientEventId: params.clientEventId,
        storageKey,
        mimeType: normalizedMime,
        sizeBytes: params.body.length,
        sha256,
        capturedAt,
      },
    });

    return {
      evidenceId: created.id,
      clientEventId: params.clientEventId,
      eventId: event.id,
      mimeType: created.mimeType,
      sizeBytes: created.sizeBytes,
      sha256: created.sha256,
      duplicate: false,
    };
  } catch (err) {
    await storage.delete(storageKey).catch(() => undefined);
    throw err;
  }
}

export async function getOwnedAttendanceEvidence(params: {
  employeeId: string;
  organizationId: string;
  clientEventId: string;
  storage?: EvidenceStorageProvider;
}): Promise<{ mimeType: string; data: Buffer }> {
  const storage = params.storage ?? defaultEvidenceStorage;

  const event = await resolveOwnedEvent({
    clientEventId: params.clientEventId,
    employeeId: params.employeeId,
    organizationId: params.organizationId,
    includeEvidence: true,
  });

  if (!event.evidence) {
    throw new AppError(ErrorCodes.NOT_FOUND, 'Attendance evidence not found', 404);
  }

  const data = await storage.read(event.evidence.storageKey);
  return { mimeType: event.evidence.mimeType, data };
}
