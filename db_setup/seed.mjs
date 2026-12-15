#!/usr/bin/env node
/**
 * Idempotent seed script for South Zone Inter-University Cricket Management System.
 * Safe to re-run without creating duplicates or overwriting existing user data.
 */
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, '..');
const require = createRequire(path.join(rootDir, 'backend-node', 'package.json'));

// Load .env from db_setup/.env or backend-node/.env if present
for (const envPath of [path.join(__dirname, '.env'), path.join(rootDir, 'backend-node', '.env')]) {
  if (fs.existsSync(envPath)) {
    const lines = fs.readFileSync(envPath, 'utf8').split(/\r?\n/);
    for (const line of lines) {
      const trimmed = line.trim();
      if (!trimmed || trimmed.startsWith('#')) continue;
      const idx = trimmed.indexOf('=');
      if (idx > 0) {
        const key = trimmed.slice(0, idx).trim();
        const val = trimmed.slice(idx + 1).trim().replace(/^["']|["']$/g, '');
        if (!process.env[key]) process.env[key] = val;
      }
    }
  }
}

const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');

const prisma = new PrismaClient();

async function main() {
  const adminEmail = (process.env.ADMIN_EMAIL || 'admin@ksrct.ac.in').toLowerCase();
  const adminName = process.env.ADMIN_NAME || 'Tournament Admin';
  const adminPassword = process.env.ADMIN_PASSWORD || 'ChangeMe123!';
  const passwordHash = await bcrypt.hash(adminPassword, 10);

  // 1. Seed default admin user (idempotent)
  await prisma.user.upsert({
    where: { email: adminEmail },
    update: {},
    create: {
      id: crypto.randomUUID(),
      email: adminEmail,
      fullName: adminName,
      passwordHash,
      role: 'admin',
      isActive: true,
      failed_login_attempts: 0,
    },
  });
  console.log(`✔ Admin user ensured: ${adminEmail}`);

  // 2. Seed accommodations from static_content.json (idempotent by id)
  const staticPath = path.join(rootDir, 'backend-node', 'src', 'data', 'static_content.json');
  if (fs.existsSync(staticPath)) {
    const staticData = JSON.parse(fs.readFileSync(staticPath, 'utf8'));
    const accommodations = Array.isArray(staticData.accommodations) ? staticData.accommodations : [];
    for (const acc of accommodations) {
      await prisma.accommodations.upsert({
        where: { id: acc.id },
        update: {},
        create: {
          id: acc.id,
          name: acc.name,
          accommodation_type: acc.accommodation_type || 'Participants Accommodation',
          address: acc.address || '',
          distance_info: acc.distance_info || null,
          check_in_time: acc.check_in_time || '12:00 PM',
          check_out_time: acc.check_out_time || '11:00 AM',
          facilities: Array.isArray(acc.facilities) ? acc.facilities : [],
          contact_label: acc.contact_label || null,
          contact_phone: acc.contact_phone || null,
          image_url: acc.image_url || null,
          map_query: acc.map_query || null,
          display_order: typeof acc.display_order === 'number' ? acc.display_order : 1,
        },
      });
    }
    console.log(`✔ Accommodations ensured: ${accommodations.length} records`);
  }

  console.log('✅ Idempotent seed completed.');
}

main()
  .catch((err) => {
    console.error('❌ Seed failed:', err);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
