import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../db';
import { requireAuth, requireRole } from '../utils/auth';

export const feedbackRouter = Router();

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
      name: parsed.data.name,
      email: parsed.data.email || null,
      phone: parsed.data.phone || null,
      role: parsed.data.role || null,
      category: parsed.data.category,
      rating: parsed.data.rating ?? null,
      message: parsed.data.message,
    },
  });
  res.status(201).json(item);
});

feedbackRouter.get('/', requireAuth, requireRole('admin', 'coordinator'), async (_req, res) => {
  const items = await prisma.feedbackSubmission.findMany({
    orderBy: { createdAt: 'desc' },
  });
  res.json(items);
});

feedbackRouter.patch('/:id', requireAuth, requireRole('admin', 'coordinator'), async (req, res) => {
  const body = req.body || {};
  const data: Record<string, unknown> = {};
  if (body.status !== undefined) data.status = String(body.status);

  const item = await prisma.feedbackSubmission.update({
    where: { id: req.params.id },
    data,
  });
  res.json(item);
});

feedbackRouter.delete('/:id', requireAuth, requireRole('admin', 'coordinator'), async (req, res) => {
  await prisma.feedbackSubmission.delete({
    where: { id: req.params.id },
  });
  res.status(204).send();
});
