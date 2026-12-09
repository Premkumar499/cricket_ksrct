# 02 — Backend Development Plan & Folder Structure

## 1. Strategic Approach

To transform `kscrt-cricket-app` from a browser-isolated static prototype into a **multi-user, real-time, horizontally scalable production platform** while preserving 100% of the existing frontend UI/UX, we adopt a **Modular Monolith Backend Architecture** built on **FastAPI (Python 3.12+)** and **PostgreSQL 16**.

### Core Guiding Principles
1. **Zero UI Disruption:** Keep all existing React routes, visual components, Tailwind/glassmorphism styling, and Capacitor Android compatibility intact; replace only the underlying data/auth plumbing.
2. **Single Authoritative Source of Truth:** Consolidate all 8 split-brain `localStorage` / hardcoded frontend datasets into normalized, ACID-compliant PostgreSQL tables seeded directly from the verified 2026–27 official tournament documents.
3. **Pragmatic Minimalism (KISS / YAGNI):** Introduce infrastructure components (Redis, PgBouncer, background workers, read replicas) strictly when justified by concurrency thresholds—avoiding premature microservices or Kubernetes complexity.
4. **Mobile + Web Parity:** Support both hosted Web SPA users and Capacitor Android APK users (`com.kscrt.cricket`) seamlessly, including offline read resilience via React Query cache persistence.

---

## 2. Backend Technology Stack Specification

### 2.1 Mandatory Core Stack

| Component | Technology | Target Version | Engineering Justification |
|---|---|---|---|
| **Backend Framework** | FastAPI | `0.115+` | Native `async`/`await`, automatic OpenAPI 3.1 generation, dependency injection (`Depends`), high throughput on Uvicorn/uvloop. |
| **Language** | Python | `3.12+` | Strong typing (`typing` / PEP 695), improved asyncio event-loop performance, rich ecosystem. |
| **Primary Database** | PostgreSQL | `16.x` | Industry-standard ACID compliance, row-level locking (`FOR UPDATE`), partial unique indexes, `JSONB` for flexible metadata, `pg_stat_statements`. |
| **ORM** | SQLAlchemy | `2.0.x` (`asyncio`) | Type-safe `Mapped[]` declarative models, explicit query control (`selectinload`/`joinedload` eliminating N+1 queries), unit-of-work transaction safety. |
| **Async DB Driver** | `asyncpg` | `0.30+` | Binary PostgreSQL wire-protocol driver delivering low-latency non-blocking database I/O. |
| **Data Validation** | Pydantic + `pydantic-settings` | `2.10+` | Rust-powered (`pydantic-core`) schema validation at API & environment boundaries. |
| **Schema Migrations** | Alembic | `1.14+` | Deterministic, version-controlled, async-compatible forward/backward schema migrations. |
| **Authentication** | JWT (`PyJWT`) + Opaque Refresh Tokens | `2.10+` | Stateless 15-minute `RS256`/`HS256` access tokens paired with revocable, rotating DB-backed refresh tokens. |
| **Password Hashing** | Argon2id (`pwdlib[argon2]` / `argon2-cffi`) | `23.1+` | OWASP-recommended memory-hard hashing resistant to GPU/ASIC brute-force attacks. |
| **Application Server** | Uvicorn (with `uvloop` & `httptools`) | `0.34+` | High-performance ASGI server supporting multi-worker process management and graceful shutdown. |
| **Reverse Proxy** | Nginx | `1.26+` (Alpine) | TLS 1.3 termination, HTTP/2, Brotli/Gzip compression, static asset caching, SSE streaming proxy, perimeter rate limiting. |
| **Containerization** | Docker & Docker Compose | `27+` / `v2` | Reproducible dev/staging/prod runtime parity with multi-stage non-root images. |
| **Automated Testing** | `pytest`, `pytest-asyncio`, `httpx` | `8.x` / `0.28+` | Full async ASGI integration testing against real PostgreSQL test containers. |
| **Load Testing** | `k6` (primary) / `Locust` (Python option) | `0.54+` | Scriptable RPS, P95/P99 latency, spike, and SSE concurrency benchmarking. |
| **Monitoring** | Prometheus + Grafana | `2.55+` / `11.x` | Time-series scraping of FastAPI, PostgreSQL (`postgres_exporter`), Redis, and host metrics. |
| **Observability** | OpenTelemetry SDK + `structlog` | `1.28+` / `24.x` | Correlation IDs, distributed span tracing across HTTP -> Service -> SQLAlchemy -> Postgres, JSON logs. |
| **CI/CD** | GitHub Actions | Hosted Runners | Automated lint, type-check, vulnerability scan, Postgres integration test suite, container build, and gated rollout. |

---

### 2.2 Evaluation of Optional & Supporting Technologies

Every optional component is evaluated against actual tournament workload requirements before inclusion:

| Technology | Verdict | When Required | Rationale & Anti-Overengineering Guardrail |
|---|---|---|---|
| **Redis (`7.4-alpine`)** | **Conditionally Included** (Optional for <=500 CCU single-node; **Mandatory for >=1,000 CCU or multi-worker SSE**) | Multi-worker production & high-concurrency tiers | Even on a single server running 4 Uvicorn worker processes, an in-memory Python dict cannot coordinate rate limits, cache invalidation, or SSE pub/sub across processes. A single 128 MB Redis container provides shared read-through caching, atomic sliding-window rate limiting, and Redis Pub/Sub for broadcasting live score updates to all Uvicorn workers. |
| **Connection Pooling (`SQLAlchemy Pool` vs `PgBouncer`)** | **Tiered Adoption** | SQLAlchemy `AsyncAdaptedQueuePool` up to 2 nodes; **PgBouncer (`transaction` mode)** at >=3 API nodes | For 1 node × 4 Uvicorn workers × `pool_size=5` (`max_overflow=5`), max connections = 40 (well below Postgres default `max_connections=100`). When horizontally scaling to 4–12 API containers, PgBouncer multiplexes hundreds of app connections onto ~60 physical Postgres server connections. |
| **Background Workers (`FastAPI BackgroundTasks` vs `Celery`)** | **Defer Celery; Use `BackgroundTasks` (and lightweight `ARQ` only if needed)** | **Do NOT deploy Celery + RabbitMQ initially** | Tournament writes (score updates, announcements, feedback, <=5 MB photo resize) contain no multi-minute distributed batch jobs. Introducing Celery + Flower + Broker adds 3 extra containers and operational failure modes for zero user benefit. FastAPI `BackgroundTasks` + `run_in_threadpool` (for Pillow WebP thumbnailing) handles initial needs; if durable retries for external webhooks/push notifications are added later, lightweight async `ARQ` reuses the existing Redis instance. |
| **Object Storage (`Local Volume` vs `S3 / Cloudflare R2 / MinIO`)** | **Abstracted via `StorageService` Protocol** | Day 1 (replaces 500 KB Base64-in-`localStorage`) | Never store binary images in PostgreSQL `BYTEA` or browser `localStorage`. On single-VPS low-cost deployment, store sanitized WebP images on a persistent Docker volume served directly by Nginx (`/media/*`). For multi-node horizontal deployment, switch `STORAGE_BACKEND=s3` (Cloudflare R2 / AWS S3) via config with zero code changes. |
| **Real-Time Transport (`SSE` vs `WebSockets`)** | **Select Server-Sent Events (SSE) + HTTP ETag Polling Fallback** | Live score & urgent announcement push | Score updates are strictly **unidirectional** (13 scorers write via standard `PATCH` REST calls; thousands of spectators read). SSE works over standard HTTP/2, auto-reconnects natively via browser `EventSource`, traverses corporate/campus firewalls cleanly, and requires no stateful WebSocket framing protocol. |

---

## 3. Repository & Backend Folder Structure

To preserve the existing Vite + React + Capacitor workspace without breaking `npm run build`, `npx cap sync android`, Vercel, or Netlify configurations, the repository maintains its existing root frontend layout while adding `backend/` and `docs/backend/` cleanly alongside `src/`:

```text
cricket-ksr/new 1/                      # Repository Root (Existing Frontend + New Backend & Docs)
├── src/                                # [PRESERVED] Existing React + TypeScript + Vite frontend
├── public/                             # [PRESERVED] Existing static frontend public assets
├── android/                            # [PRESERVED] Existing Capacitor Android project
├── source/                             # [PRESERVED] Authoritative tournament PDFs, XLSX, JSON
├── docs/
│   └── backend/                        # [DELIVERABLE] Complete Technical Blueprint (01 to 13)
│       ├── 01-project-analysis.md
│       ├── 02-backend-development-plan.md
│       ├── 03-system-architecture.md
│       ├── 04-database-design.md
│       ├── 05-data-pipeline.md
│       ├── 06-api-specification.md
│       ├── 07-frontend-integration.md
│       ├── 08-scalability-plan.md
│       ├── 09-security-plan.md
│       ├── 10-testing-strategy.md
│       ├── 11-deployment-plan.md
│       ├── 12-observability.md
│       └── 13-implementation-roadmap.md
└── backend/                            # [PLANNED] FastAPI Modular Monolith Application
    ├── app/
    │   ├── main.py                     # ASGI app factory, lifespan manager (DB/Redis init & drain)
    │   ├── api/
    │   │   ├── dependencies.py         # Shared DI providers (get_db, get_current_user, require_role, pagination)
    │   │   ├── health.py               # /health/live (shallow) & /health/ready (Postgres + Redis probe)
    │   │   └── v1/
    │   │       └── router.py           # Aggregates all domain module routers under /api/v1
    │   ├── core/
    │   │   ├── config.py               # Pydantic BaseSettings (strict env validation, fail-fast startup)
    │   │   ├── security.py             # Argon2id hashing, JWT encode/decode, refresh token generation
    │   │   ├── logging.py              # structlog JSON setup, correlation ID contextvars, PII redaction
    │   │   ├── exceptions.py           # Domain exception hierarchy & centralized RFC-style JSON handlers
    │   │   └── telemetry.py            # OpenTelemetry tracer/meter & Prometheus ASGI instrumentation
    │   ├── db/
    │   │   ├── base.py                 # DeclarativeBase, TimestampMixin, OptimisticLockMixin
    │   │   ├── session.py              # create_async_engine, async_sessionmaker, pool configuration
    │   │   └── registry.py             # Imports all ORM models for Alembic autogenerate discovery
    │   ├── modules/                    # Feature-oriented domain modules (high cohesion, low coupling)
    │   │   ├── auth/                   # Login, refresh rotation, logout, brute-force lockout
    │   │   │   ├── router.py
    │   │   │   ├── schemas.py
    │   │   │   ├── service.py
    │   │   │   ├── repository.py
    │   │   │   └── models.py           # RefreshToken ORM model
    │   │   ├── users/                  # Staff accounts (SUPER_ADMIN, TOURNAMENT_ADMIN, SCORER)
    │   │   │   ├── router.py
    │   │   │   ├── schemas.py
    │   │   │   ├── service.py
    │   │   │   ├── repository.py
    │   │   │   └── models.py           # User ORM model
    │   │   ├── tournaments/            # Tournament edition metadata, state stats, countdown config
    │   │   │   ├── router.py
    │   │   │   ├── schemas.py
    │   │   │   ├── service.py
    │   │   │   ├── repository.py
    │   │   │   └── models.py           # Tournament ORM model
    │   │   ├── teams/                  # 142 seeded universities, pools A-D, states, player rosters
    │   │   │   ├── router.py
    │   │   │   ├── schemas.py
    │   │   │   ├── service.py
    │   │   │   ├── repository.py
    │   │   │   └── models.py           # Team, TeamPlayer ORM models
    │   │   ├── venues/                 # Grounds G1-G13 + reserve grounds, map links, ground photos
    │   │   │   ├── router.py
    │   │   │   ├── schemas.py
    │   │   │   ├── service.py
    │   │   │   ├── repository.py
    │   │   │   └── models.py           # Venue ORM model
    │   │   ├── matches/                # Fixtures, live scoring, atomic bracket progression, standings/NRR
    │   │   │   ├── router.py
    │   │   │   ├── schemas.py
    │   │   │   ├── service.py          # BracketProgressionService & StandingsCalculator
    │   │   │   ├── repository.py
    │   │   │   └── models.py           # Match, TeamStanding ORM models
    │   │   ├── announcements/          # Real-time tournament alerts & notification feed
    │   │   │   ├── router.py
    │   │   │   ├── schemas.py
    │   │   │   ├── service.py
    │   │   │   ├── repository.py
    │   │   │   └── models.py           # Announcement ORM model
    │   │   ├── gallery/                # Photo upload, Pillow sanitization/WebP resize, categorized feed
    │   │   │   ├── router.py
    │   │   │   ├── schemas.py
    │   │   │   ├── service.py
    │   │   │   ├── repository.py
    │   │   │   └── models.py           # GalleryItem ORM model
    │   │   ├── logistics/              # Accommodation, FoodSpots, TransportRoutes, Contacts, Emergency
    │   │   │   ├── router.py
    │   │   │   ├── schemas.py
    │   │   │   ├── service.py
    │   │   │   ├── repository.py
    │   │   │   └── models.py           # Accommodation, FoodSpot, TransportRoute, Contact ORM models
    │   │   ├── content/                # RuleSections, QuickLinks, TouristPlaces (/discover)
    │   │   │   ├── router.py
    │   │   │   ├── schemas.py
    │   │   │   ├── service.py
    │   │   │   ├── repository.py
    │   │   │   └── models.py           # RuleSection, QuickLink, TouristPlace ORM models
    │   │   ├── feedback/               # Public rate-limited submission & admin triage workflow
    │   │   │   ├── router.py
    │   │   │   ├── schemas.py
    │   │   │   ├── service.py
    │   │   │   ├── repository.py
    │   │   │   └── models.py           # FeedbackSubmission ORM model
    │   │   ├── events/                 # SSE (/api/v1/events/stream) live score & alert broadcaster
    │   │   │   ├── router.py
    │   │   │   └── broker.py           # In-memory / Redis Pub/Sub SSE event fan-out
    │   │   └── audit/                  # Immutable administrative & security audit trail
    │   │       ├── router.py
    │   │       ├── schemas.py
    │   │       ├── service.py
    │   │       ├── repository.py
    │   │       └── models.py           # AuditLog ORM model
    │   ├── middleware/
    │   │   ├── correlation.py          # X-Request-ID generation & propagation
    │   │   ├── security_headers.py     # API security headers (nosniff, cache-control, frame-ancestors)
    │   │   ├── rate_limit.py           # Sliding-window IP & user rate limiter (Redis / memory fallback)
    │   │   └── timing.py               # Request duration logging & slow-endpoint warning
    │   ├── integrations/
    │   │   ├── cache.py                # CacheBackend protocol (RedisCache + InMemoryTTLCache fallback)
    │   │   └── storage.py              # StorageBackend protocol (LocalMediaStorage + S3CompatibleStorage)
    │   └── utils/
    │       ├── etag.py                 # Weak/strong ETag computation & If-None-Match 304 helper
    │       ├── idempotency.py          # Idempotency-Key response replay helper
    │       └── image_processor.py      # Magic-byte verification, EXIF strip, WebP thumbnailer
    ├── alembic/
    │   ├── env.py                      # Async SQLAlchemy migration runner
    │   ├── script.py.mako
    │   └── versions/                   # Numbered expand/contract migration scripts
    ├── scripts/
    │   ├── seed_tournament_2026.py     # Idempotent seeder loading 142 teams, 142 matches, venues, rules
    │   ├── create_superadmin.py        # CLI bootstrap for initial SUPER_ADMIN account
    │   └── backup_verify.sh            # Automated pg_dump & disposable restore check script
    ├── tests/
    │   ├── conftest.py                 # Async Postgres test container fixtures & auth client factories
    │   ├── unit/                       # Bracket progression, NRR math, password/JWT, image sanitizer tests
    │   ├── integration/                # Full API + PostgreSQL CRUD, transaction rollback & pagination tests
    │   ├── concurrency/                # Parallel optimistic-lock score updates & bracket race tests
    │   ├── security/                   # RBAC matrix, auth bypass, lockout, upload fuzzing, injection tests
    │   └── performance/                # k6 load, spike, stress & soak test scripts
    ├── deploy/
    │   ├── nginx/
    │   │   └── nginx.conf              # Reverse proxy, TLS, gzip, SSE proxy_buffering off, /media/ serving
    │   ├── prometheus/
    │   │   ├── prometheus.yml
    │   │   └── alerts.yml
    │   └── pgbouncer/
    │       └── pgbouncer.ini           # Optional transaction-pooler config for multi-node scale
    ├── Dockerfile                      # Multi-stage non-root production Python 3.12 image
    ├── docker-compose.yml              # Local development stack (API, Postgres 16, Redis 7)
    ├── docker-compose.prod.yml         # Production compose stack (+ Nginx, Prometheus, Grafana)
    ├── pyproject.toml                  # Dependencies, Ruff, Mypy, Pytest configuration
    ├── alembic.ini
    ├── .env.example                    # Documented environment template (zero secrets)
    └── README.md                       # Setup, migration, seeding, and runbook documentation
```

### Why Feature-Oriented Modules Over Horizontal Technical Folders?
Grouping by **domain capability** (`modules/matches/`, `modules/teams/`, `modules/logistics/`) rather than dumping 19 files into a single `models/` and `routers/` directory keeps tournament domain rules cohesive:
- We consolidate closely related static-directory entities (`Accommodation`, `FoodSpot`, `TransportRoute`, `Contact`) into a single `modules/logistics/` package and (`RuleSection`, `QuickLink`, `TouristPlace`) into `modules/content/` so we avoid creating 18 tiny boilerplate modules while keeping high-complexity domains (`matches`, `auth`, `gallery`, `feedback`) cleanly isolated.
- Cross-module writes (such as recording an `AuditLog` when `matches/service.py` updates a match result) occur strictly through **service interfaces within a shared SQLAlchemy `AsyncSession` transaction**, never through circular router imports.

---

## 4. Key Architectural Decision Records (ADRs)

### ADR-01: Modular Monolith vs. Microservices
- **Decision:** Build a single deployable FastAPI Modular Monolith backed by a single PostgreSQL database.
- **Reasoning:** The 142-team tournament domain requires strong transactional consistency between `matches` (result recording), downstream knockout `matches` (bracket advancement), `team_standings` (points/NRR), and `audit_logs`. Splitting these across microservices would replace fast ACID transactions with fragile distributed sagas while multiplying DevOps cost and latency. Module boundaries are enforced in code so any module (`gallery` or `events`) could be extracted in the future if ever warranted.

### ADR-02: Dual-Token Auth (Short-Lived JWT Access + Rotating DB-Backed Refresh Token)
- **Decision:** Issue a 15-minute signed JWT access token (returned in JSON body and held in memory by React) paired with a 7-day opaque/signed refresh token stored in PostgreSQL (`refresh_tokens` table) and delivered via `HttpOnly; Secure; SameSite=Strict` cookie for Web (with secure storage header fallback for Capacitor Android if cross-origin cookie restrictions apply).
- **Reasoning:** Pure stateless long-lived JWTs cannot be revoked immediately if a ground scorer's phone is lost during the tournament. Pure DB session lookups hit PostgreSQL on every API call. Dual-token auth gives stateless zero-DB verification for 15-minute access windows plus instant server-side revocation and token-family theft detection on refresh.

### ADR-03: Server-Sent Events (SSE) + React Query Cache Invalidation for Real-Time Updates
- **Decision:** Use `GET /api/v1/events/stream` (SSE) to push lightweight invalidation/delta events (`match.updated`, `bracket.advanced`, `announcement.published`) to connected browsers and Android apps, backed by Redis Pub/Sub across Uvicorn workers and HTTP `ETag` conditional requests (`304 Not Modified`).
- **Reasoning:** 99% of users are passive readers viewing live match statuses and daily ground assignments. SSE operates over standard HTTP, works seamlessly behind Nginx (`proxy_buffering off`), automatically reconnects on flaky stadium mobile networks (`Last-Event-ID`), and integrates in ~35 lines of frontend code by triggering `queryClient.invalidateQueries()` or `queryClient.setQueryData()`.

### ADR-04: Optimistic Concurrency Control (`version` Column) on Match Scoring
- **Decision:** Require `version: int` on all match score/status mutation payloads (`PATCH /api/v1/matches/{id}/score`).
- **Reasoning:** If two officials open the same match dialog simultaneously and submit conflicting scores, last-write-wins silently corrupts official tournament results. Checking `WHERE id = :id AND version = :version` atomically rejects stale writes with `409 Conflict` and returns the latest server state for reconciliation.
