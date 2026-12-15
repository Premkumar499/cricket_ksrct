import { Router } from 'express';
import { prisma } from '../db';
import { requireAuth, requireRole } from '../utils/auth';

export const auditRouter = Router();

auditRouter.get('/', requireAuth, requireRole('admin'), async (req, res) => {
  const limit = Math.min(parseInt(String(req.query.limit || '100'), 10), 500);
  const logs = await prisma.auditLog.findMany({
    orderBy: { createdAt: 'desc' },
    take: limit,
  });
  res.json(logs);
});
