import express, { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { validateRequest, validateQuery } from '../../middleware/validate-request.js';
import { syncSchema, historyQuerySchema } from './attendance.schema.js';
import { getContext, syncEvents, getToday, getHistory, uploadEvidence, getEvidence } from './attendance.controller.js';

export const attendanceRouter = Router();

attendanceRouter.get('/context', authenticate, getContext);
attendanceRouter.get('/today', authenticate, getToday);
attendanceRouter.get('/history', authenticate, validateQuery(historyQuerySchema), getHistory);
attendanceRouter.post('/sync', authenticate, validateRequest(syncSchema), syncEvents);
attendanceRouter.post(
  '/events/:clientEventId/evidence',
  authenticate,
  express.raw({ type: '*/*', limit: '2500kb' }),
  uploadEvidence,
);
attendanceRouter.get('/events/:clientEventId/evidence', authenticate, getEvidence);
