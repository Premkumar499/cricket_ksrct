#!/usr/bin/env node
/**
 * Cross-platform (Windows/Linux/macOS) database setup & migration runner.
 * Pushes Prisma schema to PostgreSQL and runs idempotent seed.
 */
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { execSync } from 'node:child_process';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, '..');
const backendDir = path.join(rootDir, 'backend-node');

function run(cmd, cwd) {
  console.log(`\n▶ ${cmd}`);
  execSync(cmd, { cwd, stdio: 'inherit', env: process.env });
}

try {
  run('npx prisma generate', backendDir);
  run('npx prisma db push', backendDir);
  run(`node "${path.join(__dirname, 'seed.mjs')}"`, rootDir);
  console.log('\n✅ Database setup completed successfully.');
} catch (err) {
  console.error('\n❌ Database setup failed:', err.message);
  process.exit(1);
}
