import type { Request, Response, NextFunction } from 'express';
import type { ZodSchema } from 'zod';
import { AppError, ErrorCodes } from '../utils/errors.js';

export function validateRequest(schema: ZodSchema) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    const result = schema.safeParse(req.body);
    if (!result.success) {
      const details = result.error.errors.map((e) => ({
        field: e.path.join('.'),
        message: e.message,
      }));
      next(new AppError(ErrorCodes.VALIDATION_ERROR, 'Request validation failed', 400, details));
      return;
    }
    req.body = result.data;
    next();
  };
}

export function validateQuery(schema: ZodSchema) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    const result = schema.safeParse(req.query);
    if (!result.success) {
      const details = result.error.errors.map((e) => ({
        field: e.path.join('.'),
        message: e.message,
      }));
      next(new AppError(ErrorCodes.VALIDATION_ERROR, 'Query validation failed', 400, details));
      return;
    }
    // Express 5 defines req.query as a read-only getter, so do not reassign it.
    _res.locals.validatedQuery = result.data;
    next();
  };
}
