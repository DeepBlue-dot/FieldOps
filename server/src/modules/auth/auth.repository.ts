import { prisma } from '../../config/database.js';
import type { DevicePlatform } from '../../generated/prisma/index.js';

export async function findOrgByCode(code: string) {
  return prisma.organization.findUnique({ where: { code } });
}

export async function findEmployeeByOrgAndNumber(organizationId: string, employeeNumber: string) {
  const now = new Date();
  return prisma.employee.findUnique({
    where: { organizationId_employeeNumber: { organizationId, employeeNumber } },
    include: {
      organization: { select: { id: true, code: true, name: true, timezone: true } },
      branch: { select: { id: true, code: true, name: true, address: true } },
      workSchedule: {
        select: {
          id: true,
          name: true,
          versions: {
            where: {
              effectiveFrom: { lte: now },
              OR: [{ effectiveUntil: null }, { effectiveUntil: { gt: now } }],
            },
            orderBy: { version: 'desc' },
            take: 1,
            select: {
              id: true,
              version: true,
              lateGraceMinutes: true,
              earlyLeaveGraceMinutes: true,
              days: {
                orderBy: { dayOfWeek: 'asc' },
                select: {
                  dayOfWeek: true,
                  startTime: true,
                  endTime: true,
                  isWorkingDay: true,
                },
              },
            },
          },
        },
      },
    },
  });
}

export async function upsertDevice(
  employeeId: string,
  installationId: string,
  platform: DevicePlatform,
  appVersion: string,
) {
  return prisma.employeeDevice.upsert({
    where: { employeeId_installationId: { employeeId, installationId } },
    update: { platform, appVersion, lastSeenAt: new Date(), revokedAt: null },
    create: { employeeId, installationId, platform, appVersion, lastSequence: BigInt(0) },
  });
}

export async function createRefreshSession(data: {
  employeeId: string;
  deviceId: string;
  familyId: string;
  tokenHash: string;
  expiresAt: Date;
}) {
  return prisma.refreshSession.create({ data });
}

export async function findRefreshSession(tokenHash: string) {
  return prisma.refreshSession.findUnique({ where: { tokenHash } });
}

export async function findFamilySessions(familyId: string) {
  return prisma.refreshSession.findMany({ where: { familyId } });
}

export async function revokeAllFamilySessions(familyId: string) {
  return prisma.refreshSession.updateMany({
    where: { familyId, revokedAt: null },
    data: { revokedAt: new Date() },
  });
}

export async function revokeAndReplaceSession(sessionId: string, replacedById: string) {
  return prisma.refreshSession.update({
    where: { id: sessionId },
    data: { revokedAt: new Date(), replacedById },
  });
}

export async function revokeSessionByHash(tokenHash: string) {
  return prisma.refreshSession.updateMany({
    where: { tokenHash, revokedAt: null },
    data: { revokedAt: new Date() },
  });
}
