# South Zone Inter-University Men's Cricket Tournament 2026–27

Full-stack tournament platform organized by **Anna University Sports Board (AUSB)** and hosted by **K.S. Rangasamy College of Technology (KSRCT), Tiruchengode**.

## Repository Structure

```text
.
├── frontend/               # React 19 + TypeScript + Vite + Tailwind + Capacitor Android app
├── backend/                # FastAPI + SQLAlchemy 2.0 (asyncpg) + PostgreSQL 16 + Redis + Alembic
├── deploy/                 # Nginx reverse proxy (with SSE support) & Prometheus alerting configs
├── docs/backend/           # Complete 13-document architecture, DB, API, scalability & DevOps blueprint
├── source/                 # Official AUSB / KSRCT 2026-27 fixtures & tournament documents
├── docker-compose.yml      # Local full-stack development environment
└── docker-compose.prod.yml # Production stack (+ Nginx, Prometheus, Grafana)
```

## Quick Start (Local Development)

### Offline SQLite (no Docker required)
```bash
cd backend
uv sync --all-groups
.venv/Scripts/python.exe scripts/seed_tournament_2026.py
.venv/Scripts/uvicorn.exe app.main:app --reload --port 8000
```
The backend uses `backend/offline.db` from `backend/.env`. To switch back to PostgreSQL,
set `DATABASE_URL=postgresql+asyncpg://...` and run through Alembic.

### 1. Start PostgreSQL 16 & Redis 7
```bash
docker compose up -d postgres redis
```

### 2. Run Backend Migrations, Seed 2026–27 Data & Start FastAPI
```bash
cd backend
cp .env.example .env
uv sync --all-groups
.venv/bin/alembic upgrade head
.venv/bin/python scripts/seed_tournament_2026.py
.venv/bin/uvicorn app.main:app --reload --port 8000
```
- OpenAPI Swagger UI: `http://localhost:8000/api/v1/docs`
- Health Check: `http://localhost:8000/health/ready`
- Prometheus Metrics: `http://localhost:8000/metrics`

### 3. Start Frontend (Vite Dev Server with `/api` & `/media` Proxy)
```bash
cd frontend
npm install
npm run dev
```
- Web App: `http://localhost:5173`
- Default Seeded Staff Credentials (change via `backend/.env`):
  - **Admin:** `admin@ksrct.ac.in` / `KsrctCricket@2026`
  - **Scorer:** `scorer@ksrct.ac.in` / `KsrctScorer@2026`

## Running Tests
```bash
# Backend (Unit, PostgreSQL 16 Integration & Concurrency Races)
cd backend && .venv/bin/pytest -v

# Frontend (TypeScript + Production Bundle + Vitest)
cd frontend && npm run build && npx vitest run

```

### setup db

# 1. Create the database
createdb -U postgres sziu_cricket

# 2. Apply the standalone SQL schema (creates all 19 tables, constraints, and indexes)
psql -U postgres -d sziu_cricket -f backend/scripts/schema.sql

# 3. (Optional) Populate the 142 teams, 142 matches, venues, hostels, rules, etc.
cd backend && .venv/bin/python scripts/seed_tournament_2026.py



### kill 
fuser -k 8000/tcp 5173/tcp 5174/tcp 2>/dev/null || true





# 1. Start PostgreSQL & Redis containers
docker start sziu-postgres sziu-redis

# 2. Start Backend (port 8000) & Frontend (port 5173)
(cd backend && .venv/bin/uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload) & \
(cd frontend && npm run dev)