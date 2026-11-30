import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { getMyBranch } from './branches.controller.js';

export const branchesRouter = Router();

branchesRouter.get('/me', authenticate, getMyBranch);
