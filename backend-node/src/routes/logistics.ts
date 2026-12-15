import { Router } from 'express';
import crypto from 'crypto';
import { prisma } from '../db';
import { requireAuth, requireRole } from '../utils/auth';
import staticContent from '../data/static_content.json';

export const logisticsRouter = Router();
const data = staticContent as Record<string, unknown>;

function serializeAccommodation(row: {
  id: string;
  name: string;
  accommodation_type: string;
  address: string;
  distance_info: string | null;
  check_in_time: string | null;
  check_out_time: string | null;
  facilities: unknown;
  contact_label: string | null;
  contact_phone: string | null;
  image_url: string | null;
  map_query: string | null;
  display_order: number;
}) {
  return {
    id: row.id,
    name: row.name,
    type: row.accommodation_type,
    address: row.address,
    distance: row.distance_info || '',
    checkIn: row.check_in_time || '12:00 PM',
    checkOut: row.check_out_time || '11:00 AM',
    facilities: Array.isArray(row.facilities) ? row.facilities : [],
    contact: row.contact_phone || '',
    contactLabel: row.contact_label || '',
    image: row.image_url || '',
    mapQuery: row.map_query || '',
    display_order: row.display_order,
  };
}

logisticsRouter.get('/accommodations', async (_req, res) => {
  const rows = await prisma.accommodations.findMany({
    orderBy: [{ display_order: 'asc' }, { created_at: 'desc' }],
  });
  res.json(rows.map(serializeAccommodation));
});

logisticsRouter.post('/accommodations', requireAuth, requireRole('admin'), async (req, res) => {
  const body = req.body || {};
  const name = typeof body.name === 'string' ? body.name.trim() : '';
  if (!name) {
    return res.status(422).json({ detail: 'Name is required' });
  }

  const count = await prisma.accommodations.count();
  const created = await prisma.accommodations.create({
    data: {
      id: crypto.randomUUID(),
      name: name.slice(0, 160),
      accommodation_type: String(body.type || 'Participants Accommodation').slice(0, 64),
      address: String(body.address || ''),
      distance_info: body.distance ? String(body.distance).slice(0, 160) : null,
      check_in_time: body.checkIn ? String(body.checkIn).slice(0, 32) : '12:00 PM',
      check_out_time: body.checkOut ? String(body.checkOut).slice(0, 32) : '11:00 AM',
      facilities: Array.isArray(body.facilities)
        ? body.facilities
        : ['Wi-Fi', 'Attached Bathroom', 'Hot Water', 'Common Room'],
      contact_label: body.contactLabel ? String(body.contactLabel).slice(0, 160) : null,
      contact_phone: body.contact ? String(body.contact).slice(0, 64) : null,
      image_url: body.image ? String(body.image) : null,
      map_query: body.mapQuery ? String(body.mapQuery).slice(0, 255) : null,
      display_order: typeof body.display_order === 'number' ? body.display_order : count + 1,
    },
  });
  res.status(201).json(serializeAccommodation(created));
});

logisticsRouter.patch('/accommodations/:id', requireAuth, requireRole('admin'), async (req, res) => {
  const { id } = req.params;
  const body = req.body || {};
  const existing = await prisma.accommodations.findUnique({ where: { id } });
  if (!existing) {
    return res.status(404).json({ detail: 'Accommodation not found' });
  }

  const updated = await prisma.accommodations.update({
    where: { id },
    data: {
      name: body.name !== undefined ? String(body.name).trim().slice(0, 160) : existing.name,
      accommodation_type:
        body.type !== undefined ? String(body.type).slice(0, 64) : existing.accommodation_type,
      address: body.address !== undefined ? String(body.address) : existing.address,
      distance_info:
        body.distance !== undefined
          ? body.distance
            ? String(body.distance).slice(0, 160)
            : null
          : existing.distance_info,
      check_in_time:
        body.checkIn !== undefined
          ? body.checkIn
            ? String(body.checkIn).slice(0, 32)
            : null
          : existing.check_in_time,
      check_out_time:
        body.checkOut !== undefined
          ? body.checkOut
            ? String(body.checkOut).slice(0, 32)
            : null
          : existing.check_out_time,
      facilities: Array.isArray(body.facilities) ? body.facilities : existing.facilities,
      contact_phone:
        body.contact !== undefined
          ? body.contact
            ? String(body.contact).slice(0, 64)
            : null
          : existing.contact_phone,
      image_url:
        body.image !== undefined
          ? body.image
            ? String(body.image)
            : null
          : existing.image_url,
      map_query:
        body.mapQuery !== undefined
          ? body.mapQuery
            ? String(body.mapQuery).slice(0, 255)
            : null
          : existing.map_query,
      updated_at: new Date(),
    },
  });
  res.json(serializeAccommodation(updated));
});

logisticsRouter.delete('/accommodations/:id', requireAuth, requireRole('admin'), async (req, res) => {
  const { id } = req.params;
  const existing = await prisma.accommodations.findUnique({ where: { id } });
  if (!existing) {
    return res.status(404).json({ detail: 'Accommodation not found' });
  }
  await prisma.accommodations.delete({ where: { id } });
  res.status(204).send();
});

logisticsRouter.get('/transport', (_req, res) => {
  res.json(data.transport_routes || data.transport || []);
});

logisticsRouter.get('/food', (_req, res) => {
  res.json(data.food_spots || []);
});

logisticsRouter.get('/contacts', (_req, res) => {
  res.json(data.contacts || []);
});

logisticsRouter.get('/tourist-places', (_req, res) => {
  res.json(data.tourist_places || []);
});
