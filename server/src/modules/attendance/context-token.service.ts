import { createHash } from 'node:crypto';
import { signContextToken, verifyContextToken } from '../../utils/jwt.js';
import { prisma } from '../../config/database.js';
import { AppError, ErrorCodes } from '../../utils/errors.js';
import type { ContextTokenPayload } from '../../utils/jwt.js';

/** Compute a stable hash of branch policy fields */
export function computePolicyHash(policy: {
  id: string;
  latitude: unknown;
  longitude: unknown;
  geofenceRadiusM: number;
  maxGpsAccuracyM: unknown;
}): string {
  const data = `${policy.id}|${policy.latitude}|${policy.longitude}|${policy.geofenceRadiusM}|${policy.maxGpsAccuracyM}`;
  return createHash('sha256').update(data).digest('hex').slice(0, 16);
}

/** Issue a signed context token for an employee */
export async function issueContextToken(employeeId: string): Promise<{
  employee: unknown;
  branch: unknown;
  policy: unknown;
  schedule: unknown;
  timezone: string;
  serverTime: string;
  contextToken: string;
  expiresAt: string;
}> {
  const now = new Date();

  const employee = await prisma.employee.findUnique({
    where: { id: employeeId },
    include: {
      organization: { select: { id: true, code: true, name: true, timezone: true } },
      branch: {
        include: {
          policyVersions: {
            where: {
              effectiveFrom: { lte: now },
              OR: [{ effectiveUntil: null }, { effectiveUntil: { gt: now } }],
            },
            orderBy: { version: 'desc' },
            take: 1,
          },
        },
      },
      workSchedule: {
        include: {
          versions: {
            where: {
              effectiveFrom: { lte: now },
              OR: [{ effectiveUntil: null }, { effectiveUntil: { gt: now } }],
            },
            orderBy: { version: 'desc' },
            take: 1,
            include: { days: { orderBy: { dayOfWeek: 'asc' } } },
          },
        },
      },
    },
  });

  if (!employee) throw new AppError(ErrorCodes.NOT_FOUND, 'Employee not found', 404);

  const activePolicy = employee.branch.policyVersions[0];
  if (!activePolicy) throw new AppError(ErrorCodes.NO_ACTIVE_POLICY, 'No active branch policy found', 409);

  const activeScheduleVersion = employee.workSchedule.versions[0];
  if (!activeScheduleVersion) throw new AppError(ErrorCodes.NO_ACTIVE_SCHEDULE, 'No active work schedule found', 409);

  const policyHash = computePolicyHash(activePolicy);

  const { token, expiresAt } = await signContextToken({
    sub: employee.id,
    org: employee.organizationId,
    branch: employee.branchId,
    policyVersionId: activePolicy.id,
    policyHash,
    scheduleVersionId: activeScheduleVersion.id,
  });

  return {
    employee: {
      id: employee.id,
      employeeNumber: employee.employeeNumber,
      fullName: employee.fullName,
    },
    branch: {
      id: employee.branch.id,
      code: employee.branch.code,
      name: employee.branch.name,
    },
    policy: {
      policyVersionId: activePolicy.id,
      geofenceRadiusMeters: activePolicy.geofenceRadiusM,
      maxGpsAccuracyMeters: Number(activePolicy.maxGpsAccuracyM),
      requireSelfie: activePolicy.requireSelfie ?? false,
      latitude: Number(activePolicy.latitude),
      longitude: Number(activePolicy.longitude),
      policyHash,
    },
    schedule: {
      id: employee.workSchedule.id,
      name: employee.workSchedule.name,
      versionId: activeScheduleVersion.id,
      version: activeScheduleVersion.version,
      lateGraceMinutes: activeScheduleVersion.lateGraceMinutes,
      earlyLeaveGraceMinutes: activeScheduleVersion.earlyLeaveGraceMinutes,
      days: activeScheduleVersion.days,
    },
    timezone: employee.organization.timezone,
    serverTime: now.toISOString(),
    contextToken: token,
    expiresAt: expiresAt.toISOString(),
  };
}

export { verifyContextToken };
export type { ContextTokenPayload };
