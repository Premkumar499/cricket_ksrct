import { Router } from 'express';
import { prisma } from '../db';
import { requireAuth, requireRole } from '../utils/auth';
import { eventBroker } from '../utils/eventBroker';

export const matchesRouter = Router();

matchesRouter.get('/', async (req, res) => {
  const { tournament_id, status, pool, venue_id } = req.query;
  const where: Record<string, unknown> = {};
  if (tournament_id) where.tournamentId = String(tournament_id);
  if (status) where.status = String(status);
  if (pool) where.pool = String(pool);
  if (venue_id) where.venueId = String(venue_id);

  const matches = await prisma.match.findMany({
    where,
    orderBy: [{ scheduled_date: 'asc' }, { matchNumber: 'asc' }],
  });
  res.json(matches);
});

matchesRouter.get('/:id', async (req, res) => {
  const match = await prisma.match.findUnique({
    where: { id: req.params.id },
  });
  if (!match) return res.status(404).json({ detail: 'Match not found' });
  res.json(match);
});

matchesRouter.post('/', requireAuth, requireRole('admin', 'coordinator'), async (req, res) => {
  const match = await prisma.match.create({
    data: req.body,
  });
  eventBroker.publish('match.created', match);
  res.status(201).json(match);
});

matchesRouter.patch('/:id', requireAuth, requireRole('admin', 'scorer', 'coordinator'), async (req, res) => {
  const match = await prisma.match.update({
    where: { id: req.params.id },
    data: { ...req.body, version: { increment: 1 } },
  });
  eventBroker.publish('match.updated', match);
  res.json(match);
});

matchesRouter.patch('/:id/score', requireAuth, requireRole('admin', 'scorer'), async (req, res) => {
  const match = await prisma.match.update({
    where: { id: req.params.id },
    data: { ...req.body, version: { increment: 1 } },
  });
  eventBroker.publish('match.score_updated', match);
  res.json(match);
});
