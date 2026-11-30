import type { Request, Response, NextFunction } from 'express';
import type { AuthenticatedRequest } from '../../middleware/authenticate.js';
import { prisma } from '../../config/database.js';
import { AppError, ErrorCodes } from '../../utils/errors.js';

export async function getMyBranch(req: Request, res: Response, next: NextFunction) {
  try {
    const { employeeId } = req as AuthenticatedRequest;
    const now = new Date();

    const employee = await prisma.employee.findUnique({
      where: { id: employeeId },
      select: { branchId: true },
    });
    if (!employee) throw new AppError(ErrorCodes.NOT_FOUND, 'Employee not found', 404);

    const branch = await prisma.branch.findUnique({
      where: { id: employee.branchId },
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
    });

    if (!branch) throw new AppError(ErrorCodes.NOT_FOUND, 'Branch not found', 404);

    const activePolicy = branch.policyVersions[0] ?? null;

    res.json({
      data: {
        branch: {
          id: branch.id,
          code: branch.code,
          name: branch.name,
          address: branch.address,
          isActive: branch.isActive,
          activePolicy: activePolicy
            ? {
                id: activePolicy.id,
                version: activePolicy.version,
                latitude: Number(activePolicy.latitude),
                longitude: Number(activePolicy.longitude),
                geofenceRadiusMeters: activePolicy.geofenceRadiusM,
                maxGpsAccuracyMeters: Number(activePolicy.maxGpsAccuracyM),
                effectiveFrom: activePolicy.effectiveFrom,
              }
            : null,
        },
      },
    });
  } catch (err) { next(err); }
}
