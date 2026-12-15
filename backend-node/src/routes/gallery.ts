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

galleryRouter.get('/', async (req, res) => {
  const { category, featured } = req.query;
  const where: Record<string, unknown> = {};
  if (category) where.category = String(category);
  if (featured === 'true') where.isFeatured = true;

  const items = await prisma.galleryItem.findMany({
    where,
    orderBy: [{ isFeatured: 'desc' }, { displayOrder: 'asc' }, { createdAt: 'desc' }],
  });
  res.json(items);
});

const handleGalleryUpload = async (req: AuthRequest, res: any) => {
  if (!req.file) {
    return res.status(400).json({ detail: 'No image file provided' });
  }
  const { imageUrl, thumbnailUrl } = await saveImageWithThumbnail(req.file.buffer, 'gallery');
  const item = await prisma.galleryItem.create({
    data: {
      title: req.body.title || req.file.originalname || 'Gallery Photo',
      caption: req.body.caption || null,
      category: String(req.body.category || 'MATCH').toUpperCase(),
      imageUrl,
      thumbnailUrl,
      matchId: req.body.match_id || null,
      uploaded_by: req.user?.id || null,
    },
  });
  res.status(201).json(item);
};

galleryRouter.post('/', requireAuth, requireRole('admin', 'coordinator'), upload.single('file'), handleGalleryUpload);
galleryRouter.post('/upload', requireAuth, requireRole('admin', 'coordinator'), upload.single('file'), handleGalleryUpload);

galleryRouter.delete('/:id', requireAuth, requireRole('admin'), async (req, res) => {
  await prisma.galleryItem.delete({ where: { id: req.params.id } });
  res.status(204).send();
});
