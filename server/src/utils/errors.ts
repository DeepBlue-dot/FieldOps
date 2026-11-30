// Canonical error codes used throughout the API
// Error response format: { error: { code, message, details?, requestId } }

export const ErrorCodes = {
  // Auth
  INVALID_CREDENTIALS: 'INVALID_CREDENTIALS',
  ORGANIZATION_NOT_FOUND: 'ORGANIZATION_NOT_FOUND',
  EMPLOYEE_INACTIVE: 'EMPLOYEE_INACTIVE',
  TOKEN_EXPIRED: 'TOKEN_EXPIRED',
  TOKEN_INVALID: 'TOKEN_INVALID',
  REFRESH_TOKEN_REUSED: 'REFRESH_TOKEN_REUSED',
  REFRESH_TOKEN_EXPIRED: 'REFRESH_TOKEN_EXPIRED',
  REFRESH_TOKEN_REVOKED: 'REFRESH_TOKEN_REVOKED',
  DEVICE_REVOKED: 'DEVICE_REVOKED',

  // Context token
  CONTEXT_TOKEN_INVALID: 'CONTEXT_TOKEN_INVALID',
  CONTEXT_TOKEN_INVALID_FOR_EVENT: 'CONTEXT_TOKEN_INVALID_FOR_EVENT',
  CONTEXT_TOKEN_EXPIRED: 'CONTEXT_TOKEN_EXPIRED',

  // Attendance
  NO_ACTIVE_POLICY: 'NO_ACTIVE_POLICY',
  NO_ACTIVE_SCHEDULE: 'NO_ACTIVE_SCHEDULE',
  INVALID_TRANSITION: 'INVALID_TRANSITION',
  SESSION_DEVICE_MISMATCH: 'SESSION_DEVICE_MISMATCH',
  DEVICE_SEQUENCE_REUSED: 'DEVICE_SEQUENCE_REUSED',
  WAITING_FOR_PREVIOUS_EVENT: 'WAITING_FOR_PREVIOUS_EVENT',
  DUPLICATE_EVENT: 'DUPLICATE_EVENT',
  GEOFENCE_REJECTED: 'GEOFENCE_REJECTED',
  LOCATION_UNCERTAIN: 'LOCATION_UNCERTAIN',
  MAX_ACCURACY_EXCEEDED: 'MAX_ACCURACY_EXCEEDED',
  MOCK_LOCATION_SUSPECTED: 'MOCK_LOCATION_SUSPECTED',
  STALE_LOCATION: 'STALE_LOCATION',
  INVALID_COORDINATES: 'INVALID_COORDINATES',
  INVALID_FILE_TYPE: 'INVALID_FILE_TYPE',
  FILE_TOO_LARGE: 'FILE_TOO_LARGE',
  EVIDENCE_REQUIRED: 'EVIDENCE_REQUIRED',
  DUPLICATE_EVIDENCE: 'DUPLICATE_EVIDENCE',

  // Generic
  VALIDATION_ERROR: 'VALIDATION_ERROR',
  NOT_FOUND: 'NOT_FOUND',
  INTERNAL_ERROR: 'INTERNAL_ERROR',
  FORBIDDEN: 'FORBIDDEN',
  RATE_LIMITED: 'RATE_LIMITED',
  BAD_REQUEST: 'BAD_REQUEST',
} as const;

export type ErrorCode = (typeof ErrorCodes)[keyof typeof ErrorCodes];

export class AppError extends Error {
  constructor(
    public readonly code: ErrorCode,
    message: string,
    public readonly statusCode: number = 500,
    public readonly details?: unknown[],
  ) {
    super(message);
    this.name = 'AppError';
  }
}

export function notFound(resource: string): AppError {
  return new AppError(ErrorCodes.NOT_FOUND, `${resource} not found`, 404);
}

export function unauthorized(code: ErrorCode, message: string): AppError {
  return new AppError(code, message, 401);
}

export function forbidden(code: ErrorCode, message: string): AppError {
  return new AppError(code, message, 403);
}

export function badRequest(code: ErrorCode, message: string, details?: unknown[]): AppError {
  return new AppError(code, message, 400, details);
}
