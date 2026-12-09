# 13 — Phased Implementation Roadmap

> **Execution Gate:** Per engineering governance rules, **implementation has not started yet**. Code execution begins at **Phase 3** only after stakeholder review and sign-off on Phases 1–2 (this technical blueprint) and resolution of the open decisions in Section 3.

---

## 1. Roadmap Timeline Overview

```mermaid
flowchart LR
    P1["Phase 1: Repo Analysis (Completed)"] --> P2["Phase 2: Architecture & DB Blueprint (Completed)"]
    P2 --> P3["Phase 3: FastAPI Foundation (1.5 Days)"]
    P3 --> P4["Phase 4: PostgreSQL, Alembic & Seeding (2 Days)"]
    P4 --> P5["Phase 5: Auth, Argon2id & RBAC (1.5 Days)"]
    P5 --> P6["Phase 6: Core Domain APIs, Bracket & SSE (3.5 Days)"]
    P6 --> P7["Phase 7: Frontend React Query Integration (2.5 Days)"]
    P7 --> P8["Phase 8: Caching, Concurrency & k6 Tuning (1.5 Days)"]
    P8 --> P9["Phase 9: Security Hardening & Full QA Suite (1.5 Days)"]
    P9 --> P10["Phase 10: Docker/Nginx Deploy, Monitoring & Cutover (1.5 Days)"]
```

**Total Estimated Engineering Effort (Phases 3–10):** **~15.5 Engineering Days** (~3 weeks for 1 senior engineer, or ~8–10 calendar days with 2 engineers working in parallel on Backend Phase 6 + Frontend API Client prep).

---

## 2. Detailed 10-Phase Breakdown

### Phase 1: Repository Analysis and Requirement Identification *(Status: Completed)*
- **Objectives:** Audit the entire existing React/Capacitor repository, identify all static/mock/`localStorage` dependencies, uncover defects and security flaws, and extract verified tournament rules from `source/`.
- **Development Tasks:** Inspect all 30 pages, UI components, `DataContext.tsx`, `adminAuth.ts`, `scheduleData.ts`, `mockData.ts`, `TOURNAMENT_SOURCE_DATA.md`, and `.gitignore` configs.
- **Dependencies:** Access to workspace repository.
- **Files Created:** `docs/backend/01-project-analysis.md`.
- **Expected Deliverables:** Complete inventory of pages, 19 browser storage keys, 8 split-brain bugs, 4 security flaws, and verified role/API requirements.
- **Estimated Effort:** `0.5 Day` (Done).
- **Risks:** Overlooking secondary mobile build files (`android/`). *Mitigated by full tree scan uncovering `release.keystore`.*
- **Acceptance Criteria & Verification Checklist:**
  - [x] Every frontend route (`App.tsx`) and unmounted page (`PrivacyPolicy.tsx`) documented.
  - [x] Every `localStorage` and `sessionStorage` key traced from writer to reader.
  - [x] Verified findings explicitly separated from capacity/role assumptions.

---

### Phase 2: System Architecture and Database Design *(Status: Completed — Pending Approval)*
- **Objectives:** Produce the complete production architecture, normalized PostgreSQL 16 schema, REST/SSE specification, scalability model, security plan, QA strategy, and DevOps blueprint.
- **Development Tasks:** Design modular monolith layers, 19-table 3NF ERD, optimistic/pessimistic locking rules, `/api/v1` contracts, React Query migration plan, 100–50k CCU models, OWASP security controls, and deployment/observability plans.
- **Dependencies:** Phase 1 findings.
- **Files Created:** `docs/backend/02-backend-development-plan.md` through `docs/backend/13-implementation-roadmap.md`.
- **Expected Deliverables:** 13 peer-reviewable Markdown specifications with Mermaid diagrams and measurable acceptance criteria.
- **Estimated Effort:** `1.0 Day` (Done).
- **Risks:** Overengineering with unnecessary microservices/Celery/Kubernetes. *Mitigated via strict YAGNI justifications.*
- **Acceptance Criteria & Verification Checklist:**
  - [x] All 13 required Markdown documents generated under `docs/backend/`.
  - [x] Existing frontend codebase left untouched pending approval.
  - [ ] Stakeholder sign-off on Open Decisions (Section 3).

---

### Phase 3: FastAPI Foundation and Project Setup
- **Objectives:** Scaffold the `backend/` modular monolith, configuration validation, structured logging, correlation middleware, health probes, and local Docker Compose stack—while fixing root `.gitignore` hygiene.
- **Development Tasks:**
  1. Initialize `backend/pyproject.toml` (`fastapi`, `uvicorn[standard]`, `sqlalchemy[asyncio]`, `asyncpg`, `alembic`, `pydantic-settings`, `pwdlib[argon2]`, `pyjwt`, `redis`, `pillow`, `orjson`, `structlog`, `opentelemetry-*`, `pytest`, `httpx`, `ruff`, `mypy`).
  2. Implement `app/core/config.py`, `app/core/logging.py` (with PII redaction), `app/core/exceptions.py` (standard `{ error }` envelope), and `app/middleware/correlation.py`.
  3. Implement `/health/live` and `/health/ready` plus `docker-compose.yml` (`postgres:16-alpine`, `redis:7.4-alpine`, `api`).
  4. Harden root `.gitignore` (`.env*`) and `android/.gitignore` (`*.keystore`, `*.jks`).
- **Dependencies:** Phase 2 approval.
- **Files to Create / Modify:** `backend/pyproject.toml`, `backend/.env.example`, `backend/Dockerfile`, `backend/docker-compose.yml`, `backend/app/main.py`, `backend/app/core/*`, `backend/app/api/health.py`, `backend/app/middleware/*`, `.gitignore`, `android/.gitignore`.
- **Expected Deliverables:** Running container stack passing liveness/readiness checks and CI lint/type checks.
- **Estimated Effort:** `1.5 Days`.
- **Risks:** Misconfigured async lifespan leaving unclosed Redis/DB sockets.
- **Acceptance Criteria & Verification Checklist:**
  - [ ] `docker compose up --build` starts cleanly with zero warnings.
  - [ ] `GET /health/live` and `GET /health/ready` return `200 OK` with `X-Request-ID` header.
  - [ ] `ruff check` and `mypy app` pass with zero errors.

---

### Phase 4: PostgreSQL Integration, Migrations & Static Data Seeding
- **Objectives:** Implement all SQLAlchemy 2.0 ORM models, declarative constraints, partial/composite indexes, Alembic async migrations, and the deterministic 2026–27 tournament data seeder.
- **Development Tasks:**
  1. Implement `app/db/base.py`, `app/db/session.py` (bounded pool + timeouts), and all ORM models across `app/modules/*/models.py`.
  2. Configure async `alembic/env.py` and generate migrations `0001` (`pg_trgm`, `pg_stat_statements`), `0002` (core tournament tables), and `0003` (logistics, content, feedback, audit).
  3. Build `backend/scripts/seed_tournament_2026.py` ingesting all 142 seeded teams (`scraped_fixtures_2026_27.json`), 142 matches (`scheduleData.ts` two-pass bracket FK linking), 9+4 grounds, hostels, meals, cafes, transport, contacts, emergencies, rules, places, and quick links.
- **Dependencies:** Phase 3.
- **Files to Create:** `backend/alembic.ini`, `backend/alembic/*`, `backend/app/db/*`, `backend/app/modules/*/models.py`, `backend/scripts/seed_tournament_2026.py`, `backend/tests/integration/test_migrations_and_seed.py`.
- **Expected Deliverables:** Populated, constraint-verified PostgreSQL 16 database containing 100% of verified 2026–27 tournament data.
- **Estimated Effort:** `2.0 Days`.
- **Risks:** Team name typos between `scraped_fixtures_2026_27.json` and `scheduleData.ts` breaking FK resolution during seeding. *Mitigated by strict normalization assertions in the seeder test.*
- **Acceptance Criteria & Verification Checklist:**
  - [ ] `alembic upgrade head && alembic downgrade base && alembic upgrade head` succeeds cleanly.
  - [ ] Running `seed_tournament_2026.py` twice in a row is 100% idempotent (`142` teams, `142` matches, `142` standings rows, zero duplicates).
  - [ ] Attempting to double-book Ground G1 for `(2026-12-17, FN)` fails at PostgreSQL with `UniqueViolationError`.

---

### Phase 5: Authentication, Argon2id & RBAC Authorization
- **Objectives:** Implement secure staff login, Argon2id password hashing, 15m JWT access tokens, 7d rotating refresh tokens with family reuse detection, brute-force lockout, and RBAC dependencies.
- **Development Tasks:**
  1. Implement `app/core/security.py` (Argon2id via `run_in_threadpool`, JWT sign/verify, opaque token SHA-256 hashing).
  2. Implement `modules/auth/*` (`/login`, `/refresh`, `/logout`), `modules/users/*` (`/me`, staff CRUD), and `modules/audit/*`.
  3. Implement `require_roles(*roles)` and `verify_ground_scope` dependencies in `app/api/dependencies.py` plus `scripts/create_superadmin.py`.
- **Dependencies:** Phase 4.
- **Files to Create:** `backend/app/core/security.py`, `backend/app/api/dependencies.py`, `backend/app/modules/auth/*`, `backend/app/modules/users/*`, `backend/app/modules/audit/*`, `backend/scripts/create_superadmin.py`, `backend/tests/security/test_auth_and_lockout.py`.
- **Expected Deliverables:** Hardened authentication & RBAC subsystem with immutable audit logging.
- **Estimated Effort:** `1.5 Days`.
- **Risks:** Cross-origin cookie nuances on Capacitor Android WebView. *Mitigated by dual support for `HttpOnly` cookie (Web) + secure header fallback (Capacitor native mobile).*
- **Acceptance Criteria & Verification Checklist:**
  - [ ] 5 failed logins lock account for 15 minutes (`423 Locked`).
  - [ ] Replaying an already-rotated refresh token revokes the entire token family (`401`).
  - [ ] Unprivileged/wrong-ground `SCORER` tokens receive `403 Forbidden` on restricted endpoints.

---

### Phase 6: Core Business Logic, Media Pipeline, SSE & REST APIs
- **Objectives:** Build all `/api/v1/` domain endpoints, the atomic knockout bracket progression & NRR standings engine, Pillow WebP media storage pipeline, rate-limited feedback workflow, and SSE real-time stream.
- **Development Tasks:**
  1. Implement `modules/tournaments`, `modules/teams`, and `modules/venues` (including venue photo upload).
  2. Implement `modules/matches` (`BracketProgressionService`, `StandingsCalculator` with AIU overs/all-out NRR math, optimistic `version` check, `SELECT ... FOR UPDATE` deterministic locking).
  3. Implement `modules/announcements`, `modules/gallery` (magic-byte check, EXIF strip, 1600px + 400px WebP via `StorageBackend`), `modules/logistics`, `modules/content`, `modules/feedback` (rate limit + `Idempotency-Key`), and `modules/events` (SSE + Redis Pub/Sub).
- **Dependencies:** Phase 5.
- **Files to Create:** `backend/app/modules/{tournaments,teams,venues,matches,announcements,gallery,logistics,content,feedback,events}/*`, `backend/app/integrations/{cache,storage}.py`, `backend/app/utils/*`, `backend/tests/unit/*`, `backend/tests/integration/*`.
- **Expected Deliverables:** Complete `/api/v1/` REST & SSE API matching `06-api-specification.md`.
- **Estimated Effort:** `3.5 Days`.
- **Risks:** Edge cases in rain-abandoned / walkover knockout matches. *Mitigated by explicit `result_type` (`NORMAL`, `WALKOVER`, `NO_RESULT`) requiring explicit advancing `winner_team_id` when officials decide by toss/bowl-out.*
- **Acceptance Criteria & Verification Checklist:**
  - [ ] Completing Match #139 (`SF1`) atomically populates winner into Match #142 (`FINALS`) and loser into Match #141 (`LSF`), recalculates standings, logs audit entry, and emits SSE event.
  - [ ] Uploading an `.svg` renamed to `.jpg` is rejected with `415 UNSUPPORTED_IMAGE_FORMAT`.
  - [ ] OpenAPI schema (`/api/v1/openapi.json`) validates cleanly with zero schema generation warnings.

---

### Phase 7: Frontend Integration and Static Data Retirement
- **Objectives:** Wire the existing React + Capacitor frontend to `/api/v1` via a centralized `apiClient` and TanStack React Query hooks, fix all 8 split-brain disconnects and 3 broken routes, and preserve existing UI/UX + offline read resilience.
- **Development Tasks:**
  1. Create `src/lib/apiClient.ts` (timeouts, `AbortSignal`, single-flight 401 refresh mutex, `Idempotency-Key`) and `src/context/AuthContext.tsx` (replacing `src/lib/adminAuth.ts`).
  2. Create React Query hooks in `src/hooks/api/*` + `useTournamentLiveStream.ts` (SSE -> `queryClient.invalidateQueries` with 30s ETag polling fallback).
  3. Connect all public pages (`Index`, `Schedule`, `MatchDetails`, `Results`, `Teams`, `Venue`, `Accommodation`, `Food`, `Transport`, `Contacts`, `Emergency`, `Rules`, `Gallery`, `Feedback`, `Notifications`, `Committee`, `Discover`) and all `/admin/*` pages (fixing `ManageMatches.tsx` Save dialog & `ManageTeams.tsx` emoji avatar).
  4. Mount `<Route path="/privacy-policy" element={<PrivacyPolicy />} />` in `src/App.tsx`, fix `/about` link in `More.tsx`, remove unused `src/integrations/supabase/` and `@supabase/supabase-js`, and update `.env.example`.
- **Dependencies:** Phase 6.
- **Files to Create / Modify:** `src/lib/apiClient.ts`, `src/context/AuthContext.tsx`, `src/context/DataContext.tsx`, `src/hooks/api/*`, `src/pages/**/*`, `src/components/home/{AnnouncementCard,TournamentQuickLinks,TournamentStats,AboutSection,CountdownTimer}.tsx`, `src/components/schedule/*`, `src/App.tsx`, `.env.example`, `package.json`. (Delete `src/lib/adminAuth.ts`, `src/integrations/supabase/*`).
- **Expected Deliverables:** Fully integrated multi-user Web SPA & Capacitor Android build with zero `VITE_ADMIN_PASSWORD_HASH` or mutable `localStorage` databases.
- **Estimated Effort:** `2.5 Days`.
- **Risks:** Breaking subtle UI prop shapes expected by `MatchCard` or `TeamCard`. *Mitigated by strict TypeScript DTO mappers + Vitest & Playwright component checks.*
- **Acceptance Criteria & Verification Checklist:**
  - [ ] `npm run build` (`tsc -b && vite build`) succeeds with zero TypeScript errors and zero secrets in `dist/`.
  - [ ] Admin update in Browser A appears automatically in Browser B (anonymous spectator) within `< 2 seconds` via SSE without manual page refresh.
  - [ ] Capacitor Android build (`npx cap sync android`) connects cleanly to `VITE_API_BASE_URL` and renders cached schedule when airplane mode is toggled on.

---

### Phase 8: Performance Optimization and Concurrency Hardening
- **Objectives:** Tune Redis read-through caching, single-flight stampede locks, weak `ETag` (`304`) responses, `EXPLAIN ANALYZE` query plans, and connection pool budgets; validate under `k6` load, spike, stress, and concurrency suites.
- **Development Tasks:**
  1. Enable single-flight cache coalescing, `ORJSONResponse`, and `ETag` middleware across hot read routes.
  2. Run `EXPLAIN (ANALYZE, BUFFERS)` on all repository queries and tune composite/partial indexes.
  3. Execute `tests/concurrency/` parallel race tests and `tests/performance/` `k6` scripts (`1,000 CCU` load, `5,000 CCU` spike, stress breakpoint).
- **Dependencies:** Phase 7.
- **Files to Create / Modify:** `backend/app/integrations/cache.py`, `backend/app/utils/etag.py`, `backend/tests/concurrency/*`, `backend/tests/performance/*.js`.
- **Expected Deliverables:** Benchmark report confirming P95/P99 latency, cache hit ratio, and zero race/deadlock regressions.
- **Estimated Effort:** `1.5 Days`.
- **Risks:** SSE open socket limits under high CCU. *Mitigated by tuning `ulimit -n` and Nginx `worker_connections`.*
- **Acceptance Criteria & Verification Checklist:**
  - [ ] Cached read P95 `< 50 ms`, uncached DB read P95 `< 120 ms`, score write P95 `< 180 ms` at `1,000 CCU`.
  - [ ] `0` deadlocks and `0` lost updates across 1,000 parallel simulated match updates.
  - [ ] Redis cache hit ratio `>= 90%` during steady load test.

---

### Phase 9: Security Hardening and End-to-End QA Verification
- **Objectives:** Execute full OWASP API Top 10 verification, RBAC matrix suite, least-privilege PostgreSQL role enforcement, container/dependency vulnerability scans, and Playwright E2E regression suite.
- **Development Tasks:**
  1. Configure PostgreSQL role separation (`sziu_migrator` vs `sziu_app_runtime` with append-only `audit_logs`).
  2. Run automated RBAC matrix tests, upload fuzzing tests, OWASP ZAP baseline scan, `pip-audit`, `npm audit`, and `Trivy`.
  3. Verify `android/app/release.keystore` removal from repo tracking and rotate signing secret into CI secrets.
- **Dependencies:** Phase 8.
- **Files to Create / Modify:** `backend/scripts/init_db_roles.sql`, `backend/tests/security/*`, `e2e/*.spec.ts`.
- **Expected Deliverables:** Clean security audit report and `>= 85%` automated test coverage (`>= 95%` on `auth` and `matches`).
- **Estimated Effort:** `1.5 Days`.
- **Risks:** CSP header blocking Google Maps links or Unsplash fallback images. *Mitigated by testing CSP in browser DevTools across every page.*
- **Acceptance Criteria & Verification Checklist:**
  - [ ] `0` Critical or High vulnerabilities across `pip-audit`, `npm audit`, and `Trivy`.
  - [ ] 100% of `(endpoint, role)` RBAC matrix assertions and Playwright E2E specs pass.
  - [ ] `sziu_app_runtime` DB role receives `InsufficientPrivilegeError` when attempting `DELETE`/`UPDATE` on `audit_logs` or `DROP TABLE`.

---

### Phase 10: Deployment, Monitoring & Production Validation
- **Objectives:** Provision staging & production environments, GitHub Actions CI/CD pipeline, Nginx TLS + SSE proxy, Prometheus/Grafana/Alertmanager stack, automated encrypted backups, and execute a live rehearsal drill.
- **Development Tasks:**
  1. Author `.github/workflows/ci-cd.yml`, `docker-compose.prod.yml`, `deploy/nginx/nginx.conf`, and `deploy/prometheus/{prometheus.yml,alerts.yml}`.
  2. Provision production environment, configure TLS certificates & DNS, run initial Alembic migration & `seed_tournament_2026.py`, and bootstrap `SUPER_ADMIN` + ground `SCORER` accounts.
  3. Execute `scripts/backup_verify.sh` restore drill and trigger synthetic P1 alert verification.
- **Dependencies:** Phase 9.
- **Files to Create:** `.github/workflows/ci-cd.yml`, `backend/docker-compose.prod.yml`, `backend/deploy/nginx/nginx.conf`, `backend/deploy/prometheus/*`, `backend/scripts/backup_verify.sh`.
- **Expected Deliverables:** Live, monitored, backed-up production backend integrated with the Web SPA and Android APK.
- **Estimated Effort:** `1.5 Days`.
- **Risks:** DNS TTL propagation or campus Wi-Fi firewall blocking non-standard ports. *Mitigated by serving all API, SSE, and Media traffic strictly over standard HTTPS port `443`.*
- **Acceptance Criteria & Verification Checklist:**
  - [ ] CI/CD pipeline executes lint -> security scan -> PG16 tests -> staging deploy -> manual gate -> production deploy cleanly.
  - [ ] Offsite encrypted backup completes and `backup_verify.sh` restores all 142 teams & 142 matches into a disposable container in `< 15 minutes`.
  - [ ] Grafana dashboards and Alertmanager notifications verified live with Organizing Committee tech lead.

---

## 3. Open Blockers & Decisions Requiring Approval Before Implementation

Before proceeding to **Phase 3 (Implementation)**, please review and confirm the following four architectural/product decisions:

1. **Initial Production Hosting Tier:** Confirm whether we should target **Option A (Low-Cost Single 4-vCPU/8-GB VPS + Docker Compose + Cloudflare CDN + Offsite R2 Backups, ~\$20–\$45/mo)** for the December 2026 tournament launch, or **Option B (Multi-Node Cloud VMs + Managed HA Postgres/Redis)**.
2. **Ground Scorer (`SCORER`) Role Granularity:** Confirm whether ground officials should have per-ground accounts (`SCORER` scoped to `G1`..`G13`) in addition to `TOURNAMENT_ADMIN` and `SUPER_ADMIN`, or if a single shared `TOURNAMENT_ADMIN` tier for all committee staff is preferred initially.
3. **Remaining Grounds (`G9`–`G13`) for Dec 17–18:** `TOURNAMENT_SOURCE_DATA.md` schedules 13 concurrent matches per session on Dec 17–18, while `Venue.tsx` currently defines 8 main grounds (`G1`–`G8`) + 1 reserve ground (`RG1`). Confirm whether the seeder should pre-populate placeholder `G9`–`G13` rows (editable in `/admin/venues`) or keep matches `venue_id = NULL` (`"TBD"`) until daily organizer assignment.
4. **Android Release Keystore Rotation:** Confirm approval to untrack `android/app/release.keystore` from the workspace directory and move APK signing credentials into CI secrets (or confirm if the app is already published on Google Play under that specific signing key, in which case the keystore file must be backed up securely offline before removing it from the repo!).
