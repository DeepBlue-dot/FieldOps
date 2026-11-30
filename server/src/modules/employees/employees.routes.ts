import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { getMe } from './employees.controller.js';

export const employeesRouter = Router();

employeesRouter.get('/me', authenticate, getMe);
