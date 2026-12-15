import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../db';
import { AuthRequest, requireAuth, requireRole } from '../utils/auth';
import { eventBroker } from '../utils/eventBroker';

export const announcementsRouter = Router();

const createAnnouncementSchema = z.object({
  title: z.string().trim().min(1, 'Title is required').max(200),
  message: z.string().trim().min(1, 'Message is required').optional(),
  body: z.string().trim().min(1, 'Message is required').optional(),
  announcement_type: z.enum(['info', 'important', 'update', 'INFO', 'IMPORTANT', 'UPDATE']).optional(),
  type: z.enum(['info', 'important', 'update', 'INFO', 'IMPORTANT', 'UPDATE']).optional(),
  is_pinned: z.boolean().optional(),
  isPinned: z.boolean().optional(),
  is_published: z.boolean().optional(),
  isPublished: z.boolean().optional(),
});

function serializeAnnouncement(item: any) {
  return {
    id: item.id,
    title: item.title,
    message: item.message,
    body: item.message,
    announcement_type: item.announcement_type,
    type: item.announcement_type,
    is_pinned: item.isPinned,
    isPinned: item.isPinned,
    is_published: item.isPublished,
    isPublished: item.isPublished,
    created_by: item.created_by,
    published_at: item.publishedAt ? item.publishedAt.toISOString() : null,
    publishedAt: item.publishedAt ? item.publishedAt.toISOString() : null,
    created_at: item.createdAt ? item.createdAt.toISOString() : null,
    createdAt: item.createdAt ? item.createdAt.toISOString() : null,
    updated_at: item.updatedAt ? item.updatedAt.toISOString() : null,
    updatedAt: item.updatedAt ? item.updatedAt.toISOString() : null,
  };
}

announcementsRouter.get('/', async (req, res) => {
  const includeUnpublished = req.query.include_unpublished === 'true';
  const where = includeUnpublished ? {} : { isPublished: true };
  const items = await prisma.announcement.findMany({
    where,
    orderBy: [{ isPinned: 'desc' }, { publishedAt: 'desc' }, { createdAt: 'desc' }],
  });
  res.json(items.map(serializeAnnouncement));
});

announcementsRouter.post('/', requireAuth, requireRole('admin', 'coordinator'), async (req: AuthRequest, res) => {
  const parsed = createAnnouncementSchema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(422).json({ detail: parsed.error.flatten() });
  }

  const messageText = parsed.data.message || parsed.data.body;
  if (!messageText) {
    return res.status(422).json({ detail: 'Message is required' });
  }

  const rawType = parsed.data.announcement_type || parsed.data.type || 'info';
  const announcementType = rawType.toLowerCase();
  const isPublished = parsed.data.isPublished ?? parsed.data.is_published ?? true;
  const isPinned = parsed.data.isPinned ?? parsed.data.is_pinned ?? false;

  const item = await prisma.announcement.create({
    data: {
      title: parsed.data.title,
      message: messageText,
      announcement_type: announcementType,
      isPinned,
      isPublished,
      publishedAt: isPublished ? new Date() : null,
      created_by: req.user?.id || null,
    },
  });

  const serialized = serializeAnnouncement(item);
  try {
    eventBroker.publish('announcement.created', serialized);
  } catch (err) {
    console.warn('Event publish failed after announcement commit:', err);
  }

  res.status(201).json(serialized);
});

announcementsRouter.patch('/:id', requireAuth, requireRole('admin', 'coordinator'), async (req, res) => {
  const item = await prisma.announcement.update({
    where: { id: req.params.id },
    data: req.body,
  });
  const serialized = serializeAnnouncement(item);
  try {
    eventBroker.publish('announcement.updated', serialized);
  } catch (err) {
    console.warn('Event publish failed after announcement update:', err);
  }
  res.json(serialized);
});

announcementsRouter.delete('/:id', requireAuth, requireRole('admin'), async (req, res) => {
  await prisma.announcement.delete({ where: { id: req.params.id } });
  res.status(204).send();
});
