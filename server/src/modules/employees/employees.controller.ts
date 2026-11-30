import type { Request, Response, NextFunction } from 'express';
import type { AuthenticatedRequest } from '../../middleware/authenticate.js';
import { prisma } from '../../config/database.js';
import { AppError, ErrorCodes } from '../../utils/errors.js';

export async function getMe(req: Request, res: Response, next: NextFunction) {
  try {
    const { employeeId } = req as AuthenticatedRequest;

    const employee = await prisma.employee.findUnique({
      where: { id: employeeId },
      include: {
        organization: { select: { id: true, code: true, name: true, timezone: true } },
        branch: { select: { id: true, code: true, name: true, address: true } },
        workSchedule: {
          include: {
            versions: {
              where: { effectiveFrom: { lte: new Date() }, OR: [{ effectiveUntil: null }, { effectiveUntil: { gt: new Date() } }] },
              orderBy: { version: 'desc' },
              take: 1,
              include: { days: { orderBy: { dayOfWeek: 'asc' } } },
            },
          },
        },
      },
    });

    if (!employee) throw new AppError(ErrorCodes.NOT_FOUND, 'Employee not found', 404);

    const activeVersion = employee.workSchedule.versions[0] ?? null;

    res.json({
      data: {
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
            activeVersion: activeVersion
              ? {
                  id: activeVersion.id,
                  version: activeVersion.version,
                  lateGraceMinutes: activeVersion.lateGraceMinutes,
                  earlyLeaveGraceMinutes: activeVersion.earlyLeaveGraceMinutes,
                  effectiveFrom: activeVersion.effectiveFrom,
                  days: activeVersion.days,
                }
              : null,
          },
        },
      },
    });
  } catch (err) { next(err); }
}
