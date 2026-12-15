import fs from 'fs';
import path from 'path';
import crypto from 'crypto';
import sharp from 'sharp';
import { config } from '../config';

const fullDir = path.join(config.mediaRoot, 'full');
const thumbDir = path.join(config.mediaRoot, 'thumb');

fs.mkdirSync(fullDir, { recursive: true });
fs.mkdirSync(thumbDir, { recursive: true });

export async function saveImageWithThumbnail(
  buffer: Buffer,
  prefix = 'gallery'
): Promise<{ imageUrl: string; thumbnailUrl: string }> {
  const id = crypto.randomUUID().replace(/-/g, '');
  const filename = `${prefix}_${id}.webp`;

  const fullPath = path.join(fullDir, filename);
  const thumbPath = path.join(thumbDir, filename);

  await sharp(buffer)
    .rotate()
    .resize(1600, 1600, { fit: 'inside', withoutEnlargement: true })
    .webp({ quality: 85 })
    .toFile(fullPath);

  await sharp(buffer)
    .rotate()
    .resize(480, 480, { fit: 'cover' })
    .webp({ quality: 80 })
    .toFile(thumbPath);

  return {
    imageUrl: `${config.mediaUrlPrefix}/full/${filename}`,
    thumbnailUrl: `${config.mediaUrlPrefix}/thumb/${filename}`,
  };
}
