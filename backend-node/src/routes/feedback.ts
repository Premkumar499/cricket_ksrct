import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../db';
import { requireAuth, requireRole } from '../utils/auth';

export const feedbackRouter = Router();

function serializeFeedback(item: {
  id: string;
  submitter_name: string;
  submitter_role: string;
  message: string;
  status: string;
  createdAt: Date;
}) {
  return {
    id: item.id,
    name: item.submitter_name,
    role: item.submitter_role,
    message: item.message,
    status: item.status,
    created_at: item.createdAt.toISOString(),
  };
}

const feedbackSchema = z.object({
  name: z.string().min(1).max(120),
  email: z.string().email().optional().or(z.literal('')),
  phone: z.string().max(32).optional(),
  role: z.string().max(48).optional(),
  category: z.string().max(48).default('general'),
  rating: z.number().int().min(1).max(5).optional(),
  message: z.string().min(1),
});

feedbackRouter.post('/', async (req, res) => {
  const parsed = feedbackSchema.safeParse(req.body);
  if (!parsed.success) return res.status(422).json({ detail: parsed.error.flatten() });

  const item = await prisma.feedbackSubmission.create({
    data: {
      submitter_name: parsed.data.name.slice(0, 120),
      submitter_role: (parsed.data.role || 'visitor').slice(0, 64),
      message: parsed.data.message,
      status: 'NEW',
    },
  });
  res.status(201).json(serializeFeedback(item));
});

feedbackRouter.get('/', requireAuth, requireRole('admin', 'coordinator'), async (_req, res) => {
  const items = await prisma.feedbackSubmission.findMany({
    orderBy: { createdAt: 'desc' },
  });
  res.json(items.map(serializeFeedback));
});

feedbackRouter.patch('/:id', requireAuth, requireRole('admin', 'coordinator'), async (req, res) => {
  const body = req.body || {};
  const data: Record<string, unknown> = {};
  if (body.status !== undefined) data.status = String(body.status);

  const item = await prisma.feedbackSubmission.update({
    where: { id: req.params.id },
    data,
  });
  res.json(serializeFeedback(item));
});

feedbackRouter.delete('/:id', requireAuth, requireRole('admin', 'coordinator'), async (req, res) => {
  await prisma.feedbackSubmission.delete({
    where: { id: req.params.id },
  });
  res.status(204).send();
});
