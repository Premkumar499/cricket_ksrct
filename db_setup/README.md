# Database Setup & Seeding (`db_setup`)

Portable, idempotent PostgreSQL setup and seeding package for the **South Zone Inter-University Cricket Management System**, synchronized with `backend-node/prisma/schema.prisma`.

## Contents

- `.env.example` — Environment variable template (database URL & default admin seed credentials).
- `setup.mjs` — Cross-platform (Windows / macOS / Linux) setup runner: generates Prisma client, pushes schema, and runs `seed.mjs`.
- `seed.mjs` — Idempotent seed script (admin user + accommodations from `backend-node/src/data/static_content.json`). Safe to re-run without duplicates.
- `setup.sql` — Complete, self-contained SQL setup dump.

## Prerequisites

- **Node.js** 18+
- **PostgreSQL** 14+ running and accessible via `DATABASE_URL`

## Quick Start (Windows / macOS / Linux)

1. **Configure environment variables**:
   Copy `db_setup/.env.example` to `db_setup/.env` (or `backend-node/.env`) and update `DATABASE_URL` and `ADMIN_PASSWORD`:
   ```bash
   cp db_setup/.env.example db_setup/.env
   ```
   *(On Windows PowerShell: `Copy-Item db_setup/.env.example db_setup/.env`)*

2. **Install backend dependencies** (if not already installed):
   ```bash
   cd backend-node && npm install && cd ..
   ```

3. **Run the cross-platform setup**:
   ```bash
   node db_setup/setup.mjs
   ```

4. **Re-run seeding only** (safe & idempotent):
   ```bash
   node db_setup/seed.mjs
   ```
