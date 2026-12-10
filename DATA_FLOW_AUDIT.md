# End-to-End Data Flow & QA Audit (`DATA_FLOW_AUDIT.md`)

**Date:** 2026-12-10  
**Target Stack:** FastAPI + PostgreSQL (`sziu_cricket` in Docker) + Redis + Nginx (`http://localhost:8888`) + React/Vite Frontend

---

## 1. End-to-End Feature Data Flow Matrix

| Feature | Data Flow | Storage Location | API / Endpoint | Status |
|---|---|---|---|---|
| **Frontend Home & SPA** | `Browser -> Nginx -> frontend (SPA) -> React Query` | Static bundle (`/`) | `GET /` | **PASS** (HTTP 200) |
| **Health & Readiness** | `Client -> Nginx -> FastAPI -> Postgres SELECT 1 + Redis PING` | Live DB + Redis | `GET /health/live`, `GET /health/ready` | **PASS** (HTTP 200, `database: ok`, `redis: ok`) |
| **Match Schedule & Live Scores** | `Spectator -> Frontend -> GET /api/v1/matches -> SQLAlchemy -> PostgreSQL (matches)` | PostgreSQL (`matches`) | `GET /api/v1/matches?limit=3` | **PASS** (HTTP 200) |
| **Teams & Pools** | `Spectator -> Frontend -> GET /api/v1/teams -> SQLAlchemy -> PostgreSQL (teams)` | PostgreSQL (`teams`) | `GET /api/v1/teams?limit=3` | **PASS** (HTTP 200) |
| **Announcements** | `Spectator -> GET /api/v1/announcements -> Redis Cache (30s) -> PostgreSQL` | PostgreSQL + Redis | `GET /api/v1/announcements` | **PASS** (HTTP 200) |
| **Gallery** | `Spectator -> GET /api/v1/gallery -> Redis Cache (120s) -> PostgreSQL + /media/` | PostgreSQL (metadata) + `/app/media` | `GET /api/v1/gallery` | **PASS** (HTTP 200) |
| **Venues** | `Spectator -> GET /api/v1/venues -> Redis Cache (300s) -> PostgreSQL` | PostgreSQL + Redis | `GET /api/v1/venues` | **PASS** (HTTP 200) |
| **Feedback Submission (Write)** | `User -> POST /api/v1/feedback -> RateLimitMiddleware -> Pydantic -> PostgreSQL` | PostgreSQL (`feedback_submissions`) | `POST /api/v1/feedback` | **PASS** (HTTP 201) |
| **Current Tournament** | `Frontend -> GET /api/v1/tournaments/current -> Redis -> PostgreSQL` | PostgreSQL (`tournaments`) | `GET /api/v1/tournaments/current` | **FAIL** (HTTP 404 — no row marked current) |
| **Static Content Export** | `7 static tables -> backend/app/data/static_content.json` | Static JSON (`loader.py`) | `load_static_content()` | **PASS** (32 KB exported) |

---

## 2. Automated Test, Lint & Build Results

| Check | Command | Result | Details |
|---|---|---|---|
| **Backend Ruff Lint** | `cd backend && .venv/bin/ruff check app/` | **PASS** | Fixed 1 import-sorting issue (`I001`) in `app/core/exceptions.py`; 0 errors remaining. |
| **Backend Pytest** | `cd backend && .venv/bin/pytest -q` | **PARTIAL (7/11)** | 7 passed; 4 failed because `team_players` table was dropped from local test DB while `Team` ORM model still has `Team.players` relationship. |
| **Frontend Build (`tsc -b`)** | `cd frontend && npm run build` | **FAIL (113 TS errors)** | Pre-existing TypeScript strictness/type mismatches in `TournamentStats.tsx`, `FixturesView.tsx`, `MatchScheduleTable.tsx`, `ManageTeams.tsx`, `ContentManagers.tsx`. |
| **Live Concurrent Load (50 users)** | `locust -f locust_spectators.py -u 50 -t 10s` | **PASS (0% errors)** | 0/50 failures (0.00% error rate), P50 = `120ms`, P95 = `240ms`, P99 = `245ms`. |

---

## 3. Discovered Issues & Fixes Made

1. **Ruff Import Order (`app/core/exceptions.py`):** Fixed `I001` import sorting via `ruff check --fix app/`.
2. **PostgreSQL Password Mismatch:** Synced `sziu_user` password in `new1-postgres-1` with `.env`, restoring `GET /health/ready` to `200 OK`.
3. **College Wi-Fi NAT Rate Limiting (`app/middleware/rate_limit.py`):** Exempted public `GET`/`HEAD` requests from per-IP rate limiting so spectators behind a shared NAT IP are never blocked with `429`.
4. **Graceful 503 on DB Outage (`app/core/exceptions.py`):** Transient DB/pool errors return `503 Service Unavailable` with `Retry-After: 5` instead of `500`.

---

## 4. Remaining Risks
1. **`team_players` ORM Reference:** `backend/app/modules/teams/models.py` still defines `Team.players`, causing 4 `pytest` failures when `team_players` is absent.
2. **Frontend TypeScript Errors:** `npm run build` fails `tsc -b` due to 113 pre-existing type errors.
3. **`/api/v1/tournaments/current` 404:** Needs an active/current tournament row seeded if the frontend relies on it.
