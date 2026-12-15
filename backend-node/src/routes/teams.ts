import { Router } from 'express';
import { prisma } from '../db';
import { requireAuth, requireRole } from '../utils/auth';

export const teamsRouter = Router();

teamsRouter.get('/', async (req, res) => {
  const { tournament_id, pool, search } = req.query;
  const where: Record<string, unknown> = {};
  if (tournament_id) where.tournamentId = String(tournament_id);
  if (pool) where.pool = String(pool);
  if (search) {
    where.OR = [
      { name: { contains: String(search), mode: 'insensitive' } },
      { code: { contains: String(search), mode: 'insensitive' } },
    ];
  }

  const teams = await prisma.team.findMany({
    where,
    orderBy: [{ pool: 'asc' }, { seed_number: 'asc' }, { name: 'asc' }],
  });
  res.json(teams);
});

teamsRouter.get('/:id', async (req, res) => {
  const team = await prisma.team.findUnique({
    where: { id: req.params.id },
    include: { team_players: { orderBy: { jersey_number: 'asc' } } },
  });
  if (!team) return res.status(404).json({ detail: 'Team not found' });
  res.json(team);
});

teamsRouter.get('/:id/players', async (req, res) => {
  const players = await prisma.team_players.findMany({
    where: { team_id: req.params.id },
    orderBy: [{ is_captain: 'desc' }, { jersey_number: 'asc' }, { name: 'asc' }],
  });
  res.json(players);
});

teamsRouter.post('/', requireAuth, requireRole('admin', 'coordinator'), async (req, res) => {
  const team = await prisma.team.create({ data: req.body });
  res.status(201).json(team);
});

teamsRouter.patch('/:id', requireAuth, requireRole('admin', 'coordinator'), async (req, res) => {
  const body = req.body || {};
  const data: Record<string, unknown> = {};
  if (body.name !== undefined) data.name = String(body.name);
  if (body.short_name !== undefined) data.short_name = String(body.short_name);
  if (body.shortName !== undefined) data.short_name = String(body.shortName);
  if (body.pool !== undefined) data.pool = String(body.pool);
  if (body.seed_number !== undefined) data.seed_number = Number(body.seed_number);

  const team = await prisma.team.update({ where: { id: req.params.id }, data });
  res.json(team);
});

teamsRouter.delete('/:id', requireAuth, requireRole('admin'), async (req, res) => {
  await prisma.team.delete({ where: { id: req.params.id } });
  res.status(204).send();
});
