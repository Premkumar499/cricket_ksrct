import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../db';
import { hashPassword, requireAuth, requireRole } from '../utils/auth';

export const usersRouter = Router();

usersRouter.use(requireAuth, requireRole('admin'));

usersRouter.get('/', async (_req, res) => {
  const users = await prisma.user.findMany({
    select: {
      id: true,
      email: true,
      fullName: true,
      role: true,
      isActive: true,
      createdAt: true,
    },
    orderBy: { createdAt: 'desc' },
  });
  res.json(users);
});

const createUserSchema = z.object({
  email: z.string().email(),
  full_name: z.string().min(1).max(120),
  password: z.string().min(6),
  role: z.enum(['admin', 'scorer', 'coordinator', 'viewer']).default('viewer'),
});

usersRouter.post('/', async (req, res) => {
  const parsed = createUserSchema.safeParse(req.body);
  if (!parsed.success) return res.status(422).json({ detail: parsed.error.flatten() });

  const { email, full_name, password, role } = parsed.data;
  const existing = await prisma.user.findUnique({ where: { email: email.toLowerCase() } });
  if (existing) return res.status(409).json({ detail: 'Email already registered' });

  const user = await prisma.user.create({
    data: {
      email: email.toLowerCase(),
      fullName: full_name,
      passwordHash: await hashPassword(password),
      role,
      failed_login_attempts: 0,
      isActive: true,
    },
    select: { id: true, email: true, fullName: true, role: true, isActive: true, createdAt: true },
  });
  res.status(201).json(user);
});
