import { Router } from 'express';
import { prisma } from '../db';
import { requireAuth, requireRole } from '../utils/auth';

export const tournamentsRouter = Router();

tournamentsRouter.get('/', async (_req, res) => {
  const tournaments = await prisma.tournament.findMany({
    orderBy: { startDate: 'desc' },
  });
  res.json(tournaments);
});

tournamentsRouter.get('/:id', async (req, res) => {
  const tournament = await prisma.tournament.findUnique({ where: { id: req.params.id } });
  if (!tournament) return res.status(404).json({ detail: 'Tournament not found' });
  res.json(tournament);
});

tournamentsRouter.get('/:id/standings', async (req, res) => {
  const standings = await prisma.teamStanding.findMany({
    where: { tournamentId: req.params.id },
    include: { team: true },
    orderBy: [{ points: 'desc' }, { netRunRate: 'desc' }],
  });
  res.json(standings);
});

tournamentsRouter.post('/', requireAuth, requireRole('admin'), async (req, res) => {
  const tournament = await prisma.tournament.create({ data: req.body });
  res.status(201).json(tournament);
});
