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
  const body = req.body || {};
  const count = await prisma.venue.count();
  const venue = await prisma.venue.create({
    data: {
      code: String(body.code || `G${count + 1}`).slice(0, 16),
      name: String(body.name || 'New Venue').slice(0, 160),
      address: String(body.address || ''),
      description: body.description ?? null,
      map_link: body.map_link ?? body.mapLink ?? null,
      imageUrl: body.imageUrl ?? body.image_url ?? null,
      facilities: Array.isArray(body.facilities) ? body.facilities : [],
      rules: Array.isArray(body.rules) ? body.rules : [],
      is_reserve: Boolean(body.is_reserve ?? false),
      displayOrder: Number(body.displayOrder ?? body.display_order ?? count + 1),
    },
  });
  res.status(201).json(venue);
});

venuesRouter.patch('/:id', requireAuth, requireRole('admin'), async (req, res) => {
  const body = req.body || {};
  const data: Record<string, unknown> = {};
  if (body.code !== undefined) data.code = String(body.code).slice(0, 16);
  if (body.name !== undefined) data.name = String(body.name).slice(0, 160);
  if (body.address !== undefined) data.address = String(body.address);
  if (body.description !== undefined) data.description = body.description;
  if (body.map_link !== undefined || body.mapLink !== undefined) {
    data.map_link = body.map_link ?? body.mapLink ?? null;
  }
  if (body.imageUrl !== undefined || body.image_url !== undefined) {
    data.imageUrl = body.imageUrl ?? body.image_url ?? null;
  }
  if (body.is_reserve !== undefined) data.is_reserve = Boolean(body.is_reserve);
  if (body.displayOrder !== undefined || body.display_order !== undefined) {
    data.displayOrder = Number(body.displayOrder ?? body.display_order);
  }

  const venue = await prisma.venue.update({
    where: { id: req.params.id },
    data,
  });
  res.json(venue);
});

venuesRouter.delete('/:id', requireAuth, requireRole('admin'), async (req, res) => {
  await prisma.venue.delete({ where: { id: req.params.id } });
  res.status(204).send();
});
