import { Router } from 'express';
import { prisma } from '../db';
import { requireAuth, requireRole } from '../utils/auth';

export const venuesRouter = Router();

venuesRouter.get('/', async (_req, res) => {
  const venues = await prisma.venue.findMany({
    orderBy: [{ displayOrder: 'asc' }, { name: 'asc' }],
  });
  res.json(venues);
});

venuesRouter.get('/:id', async (req, res) => {
  const venue = await prisma.venue.findUnique({ where: { id: req.params.id } });
  if (!venue) return res.status(404).json({ detail: 'Venue not found' });
  res.json(venue);
});

venuesRouter.post('/', requireAuth, requireRole('admin'), async (req, res) => {
  const venue = await prisma.venue.create({ data: req.body });
  res.status(201).json(venue);
});
