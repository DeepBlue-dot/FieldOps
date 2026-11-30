import type { Request, Response, NextFunction } from 'express';
import { verifyAccessToken } from '../utils/jwt.js';
import { AppError, ErrorCodes } from '../utils/errors.js';
import { logger } from '../config/logger.js';

export interface AuthenticatedRequest extends Request {
  employeeId: string;
  organizationId: string;
  deviceId: string;
  sessionId: string;
  requestId: string;
}

export function authenticate(req: Request, res: Response, next: NextFunction): void {
  void (async () => {
    try {
      const authHeader = req.headers.authorization;
      if (!authHeader?.startsWith('Bearer ')) {
        throw new AppError(ErrorCodes.TOKEN_INVALID, 'Missing or malformed Authorization header', 401);
      }

      const token = authHeader.slice(7);
      const payload = await verifyAccessToken(token);

      const authedReq = req as AuthenticatedRequest;
      authedReq.employeeId = payload.sub;
      authedReq.organizationId = payload.org;
      authedReq.deviceId = payload.did;
      authedReq.sessionId = payload.sid ?? '';

      logger.debug({ employeeId: payload.sub }, 'Authenticated request');
      next();
    } catch (err) {
      if (err instanceof AppError) {
        next(err);
        return;
      }
      const error = err as Error;
      if (error.name === 'JWTExpired') {
        next(new AppError(ErrorCodes.TOKEN_EXPIRED, 'Access token has expired', 401));
      } else {
        next(new AppError(ErrorCodes.TOKEN_INVALID, 'Invalid access token', 401));
      }
    }
  })();
}
