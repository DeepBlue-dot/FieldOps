import type { Request, Response, NextFunction } from 'express';
import { loginService, refreshService, logoutService } from './auth.service.js';
import { loginSchema, refreshSchema, logoutSchema } from './auth.schema.js';
import { AppError, ErrorCodes } from '../../utils/errors.js';

export async function login(req: Request, res: Response, next: NextFunction) {
  try {
    const input = loginSchema.parse(req.body);
    const result = await loginService(input);
    res.status(200).json({ data: result });
  } catch (err) { next(err); }
}

export async function refresh(req: Request, res: Response, next: NextFunction) {
  try {
    const { refreshToken } = refreshSchema.parse(req.body);
    const result = await refreshService(refreshToken);
    res.status(200).json({ data: result });
  } catch (err) { next(err); }
}

export async function logout(req: Request, res: Response, next: NextFunction) {
  try {
    const { refreshToken } = logoutSchema.parse(req.body);
    await logoutService(refreshToken);
    res.status(204).send();
  } catch (err) {
    if (err instanceof AppError && err.code === ErrorCodes.REFRESH_TOKEN_REVOKED) {
      res.status(204).send(); // idempotent logout
      return;
    }
    next(err);
  }
}
