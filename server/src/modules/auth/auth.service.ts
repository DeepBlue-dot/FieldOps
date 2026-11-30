import argon2 from 'argon2';
import { randomUUID } from 'node:crypto';
import { signAccessToken, generateRefreshToken, hashToken } from '../../utils/jwt.js';
import { AppError, ErrorCodes, unauthorized } from '../../utils/errors.js';
import { env } from '../../config/env.js';
import {
  findOrgByCode,
  findEmployeeByOrgAndNumber,
  upsertDevice,
  createRefreshSession,
  findRefreshSession,
  findFamilySessions,
  revokeAllFamilySessions,
  revokeAndReplaceSession,
  revokeSessionByHash,
} from './auth.repository.js';
import type { LoginInput } from './auth.schema.js';
import type { DevicePlatform } from '../../generated/prisma/index.js';

export async function loginService(input: LoginInput) {
  // 1. Find org
  const org = await findOrgByCode(input.organizationCode);
  if (!org) throw new AppError(ErrorCodes.ORGANIZATION_NOT_FOUND, 'Organization not found', 401);

  // 2. Find employee by org + employee number
  const employee = await findEmployeeByOrgAndNumber(org.id, input.employeeId);
  if (!employee) throw unauthorized(ErrorCodes.INVALID_CREDENTIALS, 'Invalid credentials');

  // 3. Check employee status
  if (employee.status !== 'ACTIVE') {
    throw new AppError(ErrorCodes.EMPLOYEE_INACTIVE, 'Employee account is not active', 401);
  }

  // 4. Verify password
  const valid = await argon2.verify(employee.passwordHash, input.password);
  if (!valid) throw unauthorized(ErrorCodes.INVALID_CREDENTIALS, 'Invalid credentials');

  // 5. Upsert device
  const device = await upsertDevice(
    employee.id,
    input.deviceInstallationId,
    input.platform as DevicePlatform,
    input.appVersion,
  );

  // 6. Create refresh session
  const rawRefreshToken = generateRefreshToken();
  const tokenHash = hashToken(rawRefreshToken);
  const familyId = randomUUID();
  const expiresAt = new Date(Date.now() + env.REFRESH_TOKEN_TTL_DAYS * 24 * 60 * 60 * 1000);

  const session = await createRefreshSession({
    employeeId: employee.id,
    deviceId: device.id,
    familyId,
    tokenHash,
    expiresAt,
  });

  // 7. Sign access token
  const accessToken = await signAccessToken({
    sub: employee.id,
    org: org.id,
    sid: session.id,
    did: device.id,
  });

  return {
    accessToken,
    refreshToken: rawRefreshToken,
    expiresIn: env.ACCESS_TOKEN_TTL_SECONDS,
    employee: {
      id: employee.id,
      employeeNumber: employee.employeeNumber,
      fullName: employee.fullName,
      status: employee.status,
      organization: employee.organization,
      branch: employee.branch,
      workSchedule: {
        id: employee.workSchedule.id,
        name: employee.workSchedule.name,
        activeVersion: employee.workSchedule.versions[0] ?? null,
      },
    },
  };
}

export async function refreshService(rawToken: string) {
  const tokenHash = hashToken(rawToken);
  const session = await findRefreshSession(tokenHash);

  if (!session) throw new AppError(ErrorCodes.REFRESH_TOKEN_REVOKED, 'Refresh token not found', 401);

  // Check family for compromise (a revoked token that has NOT been replaced means reuse)
  const familySessions = await findFamilySessions(session.familyId);
  const hasCompromise = familySessions.some(
    (s) => s.revokedAt !== null && s.replacedById === null && s.id !== session.id,
  );
  if (hasCompromise) {
    await revokeAllFamilySessions(session.familyId);
    throw new AppError(ErrorCodes.REFRESH_TOKEN_REUSED, 'Token family compromised; please log in again', 401);
  }

  if (session.revokedAt !== null) throw new AppError(ErrorCodes.REFRESH_TOKEN_REVOKED, 'Refresh token has been revoked', 401);
  if (session.expiresAt < new Date()) throw new AppError(ErrorCodes.REFRESH_TOKEN_EXPIRED, 'Refresh token has expired', 401);

  // Issue new token
  const rawNew = generateRefreshToken();
  const newHash = hashToken(rawNew);
  const expiresAt = new Date(Date.now() + env.REFRESH_TOKEN_TTL_DAYS * 24 * 60 * 60 * 1000);
  const newSession = await createRefreshSession({
    employeeId: session.employeeId,
    deviceId: session.deviceId,
    familyId: session.familyId,
    tokenHash: newHash,
    expiresAt,
  });
  await revokeAndReplaceSession(session.id, newSession.id);

  const accessToken = await signAccessToken({
    sub: session.employeeId,
    org: '', // org stored in DB not in refresh session — look it up below
    sid: newSession.id,
    did: session.deviceId,
  });

  // Re-fetch org for access token
  const { prisma } = await import('../../config/database.js');
  const employee = await prisma.employee.findUnique({ where: { id: session.employeeId }, select: { organizationId: true } });
  const orgId = employee?.organizationId ?? '';

  const freshAccessToken = await signAccessToken({
    sub: session.employeeId,
    org: orgId,
    sid: newSession.id,
    did: session.deviceId,
  });

  return { accessToken: freshAccessToken, refreshToken: rawNew, expiresIn: env.ACCESS_TOKEN_TTL_SECONDS };
}

export async function logoutService(rawToken: string) {
  const tokenHash = hashToken(rawToken);
  await revokeSessionByHash(tokenHash);
}
