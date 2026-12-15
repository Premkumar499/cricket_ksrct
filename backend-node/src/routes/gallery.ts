import { Router } from 'express';
import multer from 'multer';
import { prisma } from '../db';
import { config } from '../config';
import { AuthRequest, requireAuth, requireRole } from '../utils/auth';
import { saveImageWithThumbnail } from '../utils/storage';

export const galleryRouter = Router();

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: config.maxUploadBytes },
});

function formatGalleryItem(item: any) {
  return {
    ...item,
    image_url: item.imageUrl,
    thumbnail_url: item.thumbnailUrl,
    match_id: item.matchId,
    display_order: item.displayOrder,
    created_at: item.createdAt,
  };
}

galleryRouter.get('/', async (req, res) => {
  const { category } = req.query;
  const where: Record<string, unknown> = {};
  if (category) where.category = String(category);

  const items = await prisma.galleryItem.findMany({
    where,
    orderBy: [{ displayOrder: 'asc' }, { createdAt: 'desc' }],
  });
  res.json(items.map(formatGalleryItem));
});

const handleGalleryUpload = async (req: AuthRequest, res: any) => {
  if (!req.file) {
    return res.status(400).json({ detail: 'No image file provided' });
  }
  const { imageUrl, thumbnailUrl } = await saveImageWithThumbnail(req.file.buffer, 'gallery');
  const item = await prisma.galleryItem.create({
    data: {
      caption: String(req.body.caption || req.body.title || req.file.originalname || 'Gallery Photo').slice(0, 255),
      category: String(req.body.category || 'matches').toLowerCase().slice(0, 24),
      imageUrl,
      thumbnailUrl,
      file_size_bytes: req.file.size,
      mime_type: req.file.mimetype || 'image/webp',
      matchId: req.body.match_id || null,
      uploaded_by: req.user?.id || null,
      displayOrder: Number(req.body.display_order || 0),
    },
  });
  res.status(201).json(formatGalleryItem(item));
};

galleryRouter.post('/', requireAuth, requireRole('admin', 'coordinator'), upload.single('file'), handleGalleryUpload);
galleryRouter.post('/upload', requireAuth, requireRole('admin', 'coordinator'), upload.single('file'), handleGalleryUpload);

galleryRouter.delete('/:id', requireAuth, requireRole('admin'), async (req, res) => {
  await prisma.galleryItem.delete({ where: { id: req.params.id } });
  res.status(204).send();
});
