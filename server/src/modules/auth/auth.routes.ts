import { Router } from 'express';
import { login, refresh, logout } from './auth.controller.js';
import { validateRequest } from '../../middleware/validate-request.js';
import { loginSchema, refreshSchema, logoutSchema } from './auth.schema.js';

export const authRouter = Router();

authRouter.post('/login', validateRequest(loginSchema), login);
authRouter.post('/refresh', validateRequest(refreshSchema), refresh);
authRouter.post('/logout', validateRequest(logoutSchema), logout);
