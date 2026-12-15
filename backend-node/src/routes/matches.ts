import { Router } from 'express';
import { prisma } from '../db';
import { requireAuth, requireRole } from '../utils/auth';
import { eventBroker } from '../utils/eventBroker';

export const matchesRouter = Router();

async function syncDownstreamMatches(tx: any, match: any) {
  if (match.status === 'COMPLETED' && match.winner_team_id && match.team1_id && match.team2_id) {
    const loserId = match.winner_team_id === match.team1_id ? match.team2_id : match.team1_id;
    const downstream1 = await tx.match.findMany({ where: { source_match1_id: match.id } });
    for (const dm of downstream1) {
      if (dm.status === 'COMPLETED') continue;
      const outcome = String(dm.source_match1_outcome || '').toUpperCase();
      const advTeam = outcome === 'LOSER' ? loserId : match.winner_team_id;
      if (dm.team1_id !== advTeam) {
        await tx.match.update({ where: { id: dm.id }, data: { team1_id: advTeam, version: { increment: 1 } } });
      }
    }
    const downstream2 = await tx.match.findMany({ where: { source_match2_id: match.id } });
    for (const dm of downstream2) {
      if (dm.status === 'COMPLETED') continue;
      const outcome = String(dm.source_match2_outcome || '').toUpperCase();
      const advTeam = outcome === 'LOSER' ? loserId : match.winner_team_id;
      if (dm.team2_id !== advTeam) {
        await tx.match.update({ where: { id: dm.id }, data: { team2_id: advTeam, version: { increment: 1 } } });
      }
    }
  } else if (match.status === 'UPCOMING' || !match.winner_team_id) {
    const downstream1 = await tx.match.findMany({ where: { source_match1_id: match.id } });
    for (const dm of downstream1) {
      if (dm.status === 'COMPLETED') continue;
      if (dm.team1_id !== null) {
        await tx.match.update({ where: { id: dm.id }, data: { team1_id: null, version: { increment: 1 } } });
      }
    }
    const downstream2 = await tx.match.findMany({ where: { source_match2_id: match.id } });
    for (const dm of downstream2) {
      if (dm.status === 'COMPLETED') continue;
      if (dm.team2_id !== null) {
        await tx.match.update({ where: { id: dm.id }, data: { team2_id: null, version: { increment: 1 } } });
      }
    }
  }
}

function formatMatch(
  m: any,
  venueMap: Map<string, { code: string; name: string }>
) {
  const venueInfo = m.venueId ? venueMap.get(m.venueId) : undefined;
  return {
    ...m,
    status: m.status ? String(m.status).toLowerCase() : 'upcoming',
    session: m.session === 'FN' ? 'Morning' : m.session === 'AN' ? 'Afternoon' : m.session,
    venue_id: m.venueId ?? null,
    team1: m.teams_matches_team1_idToteams?.name ?? m.team1_placeholder ?? 'TBD',
    team2: m.teams_matches_team2_idToteams?.name ?? m.team2_placeholder ?? 'TBD',
    date: m.scheduled_date ? new Date(m.scheduled_date).toISOString().slice(0, 10) : '',
    venue: venueInfo ? `${venueInfo.code} - ${venueInfo.name}` : 'TBD',
    team1Score: m.team1_score_display ?? undefined,
    team2Score: m.team2_score_display ?? undefined,
    result: m.resultSummary ?? undefined,
  };
}

matchesRouter.get('/', async (req, res) => {
  const { tournament_id, status, pool, venue_id } = req.query;
  const where: Record<string, unknown> = {};
  if (tournament_id) where.tournamentId = String(tournament_id);
  if (status) where.status = String(status);
  if (pool) where.pool = String(pool);
  if (venue_id) where.venueId = String(venue_id);

  const [matches, venues] = await Promise.all([
    prisma.match.findMany({
      where,
      include: {
        teams_matches_team1_idToteams: { select: { name: true, short_name: true } },
        teams_matches_team2_idToteams: { select: { name: true, short_name: true } },
      },
      orderBy: [{ scheduled_date: 'asc' }, { matchNumber: 'asc' }],
    }),
    prisma.venue.findMany({ select: { id: true, code: true, name: true } }),
  ]);

  const venueMap = new Map(venues.map((v) => [v.id, { code: v.code, name: v.name }]));
  res.json(matches.map((m) => formatMatch(m, venueMap)));
});

matchesRouter.get('/:id', async (req, res) => {
  const [match, venues] = await Promise.all([
    prisma.match.findUnique({
      where: { id: req.params.id },
      include: {
        teams_matches_team1_idToteams: { select: { name: true, short_name: true } },
        teams_matches_team2_idToteams: { select: { name: true, short_name: true } },
      },
    }),
    prisma.venue.findMany({ select: { id: true, code: true, name: true } }),
  ]);
  if (!match) return res.status(404).json({ detail: 'Match not found' });
  const venueMap = new Map(venues.map((v) => [v.id, { code: v.code, name: v.name }]));
  res.json(formatMatch(match, venueMap));
});

matchesRouter.post('/', requireAuth, requireRole('admin', 'coordinator'), async (req, res) => {
  const match = await prisma.match.create({
    data: req.body,
  });
  eventBroker.publish('match.created', match);
  res.status(201).json(match);
});

matchesRouter.patch('/:id', requireAuth, requireRole('admin', 'scorer', 'coordinator'), async (req, res) => {
  const { id } = req.params;
  const body = req.body || {};
  const venueId = body.venueId !== undefined ? body.venueId : body.venue_id;
  const team1_id = body.team1_id;
  const team2_id = body.team2_id;
  const status = body.status ? String(body.status).toUpperCase() : undefined;
  const winner_team_id = body.winner_team_id;

  const existing = await prisma.match.findUnique({ where: { id } });
  if (!existing) {
    return res.status(404).json({ detail: 'Match not found' });
  }

  const nextTeam1 = team1_id !== undefined ? team1_id : existing.team1_id;
  const nextTeam2 = team2_id !== undefined ? team2_id : existing.team2_id;
  if (nextTeam1 && nextTeam2 && nextTeam1 === nextTeam2) {
    return res.status(400).json({ detail: 'Team 1 and Team 2 must be different' });
  }

  if (venueId !== undefined && venueId !== null && venueId !== '') {
    const venue = await prisma.venue.findUnique({ where: { id: venueId } });
    if (!venue) {
      return res.status(400).json({ detail: 'Assigned ground not found' });
    }
  }

  const nextWinner =
    status === 'UPCOMING' && winner_team_id === undefined
      ? null
      : winner_team_id !== undefined
        ? winner_team_id || null
        : existing.winner_team_id;
  if (nextWinner && nextWinner !== nextTeam1 && nextWinner !== nextTeam2) {
    return res.status(400).json({ detail: 'Winner must be either Team 1 or Team 2' });
  }

  const data: Record<string, unknown> = { version: { increment: 1 } };
  if (venueId !== undefined) data.venueId = venueId || null;
  if (team1_id !== undefined) data.team1_id = team1_id || null;
  if (team2_id !== undefined) data.team2_id = team2_id || null;
  if (status !== undefined) data.status = status;
  if (winner_team_id !== undefined) {
    data.winner_team_id = winner_team_id || null;
  } else if (status === 'UPCOMING') {
    data.winner_team_id = null;
  }
  if (body.resultSummary !== undefined) data.resultSummary = body.resultSummary;
  if (body.result_summary !== undefined) data.resultSummary = body.result_summary;

  const match = await prisma.$transaction(async (tx) => {
    const m = await tx.match.update({
      where: { id },
      data,
    });
    await syncDownstreamMatches(tx, m);
    return m;
  });

  try {
    eventBroker.publish('match.updated', match);
  } catch {
    // Do not fail committed DB update if SSE publish fails
  }
  res.json(match);
});

matchesRouter.patch('/:id/score', requireAuth, requireRole('admin', 'scorer'), async (req, res) => {
  const { id } = req.params;
  const body = req.body || {};
  const existing = await prisma.match.findUnique({ where: { id } });
  if (!existing) {
    return res.status(404).json({ detail: 'Match not found' });
  }

  const status = body.status ? String(body.status).toUpperCase() : existing.status;
  const winner_team_id =
    status === 'UPCOMING' && body.winner_team_id === undefined
      ? null
      : body.winner_team_id !== undefined
        ? body.winner_team_id || null
        : existing.winner_team_id;

  if (winner_team_id && winner_team_id !== existing.team1_id && winner_team_id !== existing.team2_id) {
    return res.status(400).json({ detail: 'Winner must be either Team 1 or Team 2' });
  }

  if (status === 'COMPLETED' && !winner_team_id && !['TIE', 'NO_RESULT', 'ABANDONED'].includes(String(body.result_type || existing.result_type || '').toUpperCase())) {
    return res.status(400).json({ detail: 'A completed match requires a winner' });
  }

  const updateData: Record<string, unknown> = { version: { increment: 1 } };
  const allowedFields = [
    'status', 'team1_runs', 'team1_wickets', 'team1_overs', 'team1_score_display',
    'team2_runs', 'team2_wickets', 'team2_overs', 'team2_score_display',
    'winner_team_id', 'result_type', 'player_of_match',
  ];
  for (const field of allowedFields) {
    if (body[field] !== undefined) {
      if (field === 'status') {
        updateData[field] = String(body[field]).toUpperCase();
      } else if (field === 'winner_team_id') {
        updateData[field] = body[field] || null;
      } else {
        updateData[field] = body[field];
      }
    }
  }
  if (status === 'UPCOMING' && body.winner_team_id === undefined) {
    updateData.winner_team_id = null;
  }
  if (body.result_summary !== undefined) updateData.resultSummary = body.result_summary;
  if (body.resultSummary !== undefined) updateData.resultSummary = body.resultSummary;

  const updatedMatch = await prisma.$transaction(async (tx) => {
    const m = await tx.match.update({ where: { id }, data: updateData });
    await syncDownstreamMatches(tx, m);
    return m;
  });

  try {
    eventBroker.publish('match.score_updated', updatedMatch);
    eventBroker.publish('match.updated', updatedMatch);
  } catch {
    // Do not fail committed DB update if SSE publish fails
  }
  res.json(updatedMatch);
});
