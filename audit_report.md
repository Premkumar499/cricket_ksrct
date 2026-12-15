# KSRCT Cricket Local – Complete Testing and Quality Audit Report

**Audit Mode:** Strictly Read-Only (zero files, database records, containers, or configurations modified).  
**Repository State:** `origin/main` (`a60f237`) with local `README.md` update.

---

## A. Executive Summary

- **Overall Project Health:** **Not Ready for Production / Play Store Release** — Core backend API, PostgreSQL (`sziu_cricket`), Redis, and Vite dev server (`localhost:5173`) are operational, but the TypeScript production build (`tsc -b`), Docker Compose frontend build/proxy, backend auth integration tests, and frontend test suite all have failures or missing coverage.
- **Checks Executed:**
  - **PASS:** Backend `ruff check .`, Frontend `npm run lint`, 8/14 backend `pytest` tests, 9/9 live API & health endpoints (on `8000`, `8080`, `5173`), PostgreSQL schema & Alembic `head` (`907f87c6fbc3`) verification, API docs exposure check (`/docs`, `/openapi.json` → `404`).
  - **FAIL:** Frontend `npx tsc -b` (3 errors in `calendar.tsx`), Backend `pytest` (2 failed, 4 setup errors), Frontend `npm test` (missing `"test"` script in `frontend/package.json`).
  - **NOT TESTED:** Built `.apk` binary inspection (no `.apk` file found in workspace), browser-based responsive/accessibility/WCAG 2.2 AA rendering checks across 8 viewports, and authenticated write/mutation endpoints (read-only rule).

---

## B. Test Results Summary

| Category | Check / Target | Status | Notes |
|---|---|---|---|
| Backend Lint | `cd backend && .venv/bin/ruff check .` | **PASS** | `All checks passed!` |
| Backend Tests | `cd backend && .venv/bin/pytest -v` | **FAIL** | 8 passed, 2 failed, 4 errors (14 total) |
| Frontend Lint | `cd frontend && npm run lint` | **PASS** | 0 errors, 0 warnings |
| Frontend TypeScript | `cd frontend && npx tsc -b` | **FAIL** | 3 errors in `src/components/ui/calendar.tsx` |
| Frontend Unit Tests | `cd frontend && npm test` | **FAIL** | `Missing script: "test"` in `frontend/package.json` |
| Live API (Backend `8000`) | 9 endpoints (`/health/*`, `/api/v1/*`) | **PASS** | All returned HTTP `200` (1.9ms–30.9ms) |
| Live API (Frontend `8080`) | 9 endpoints (`/health/*`, `/api/v1/*`) | **PASS** | All returned HTTP `200` (currently running container) |
| Live API (Vite `5173`) | 9 endpoints (`/health/*`, `/api/v1/*`) | **PASS** | All returned HTTP `200` (2.5ms–10.2ms) |
| Database Schema | `sziu_cricket` (`public` schema) | **PASS** | 20 tables present, Alembic at `907f87c6fbc3` |
| API Docs Exposure | `/docs`, `/openapi.json` on `8000` | **PASS** | Both return HTTP `404` |
| Android APK Binary | Workspace `.apk` search | **NOT TESTED** | No `.apk` file found in workspace |
| Responsive / WCAG UI | 320px–1920px browser audit | **NOT TESTED** | Requires live browser DOM/visual inspection |

---

## C. Findings by Severity

### High
- **F-01 | Frontend Production Build Fails (`tsc -b`)**
  - **Component:** Frontend (`frontend/src/components/ui/calendar.tsx:47-48`)
  - **Evidence:** `npx tsc -b` fails with 3 errors: `IconLeft` does not exist in `Partial<CustomComponents>` (`react-day-picker` v9 uses `Chevron`), plus implicit `any` on `className`.
  - **Impact:** `npm run build` and `docker compose build frontend` fail on clean `origin/main` (`a60f237`).
  - **Recommendation:** Update `calendar.tsx` to use `Chevron` instead of `IconLeft`/`IconRight`.

- **F-02 | Docker Compose Frontend Nginx Missing API Proxy in `Dockerfile`**
  - **Component:** Docker / Frontend (`frontend/Dockerfile`)
  - **Evidence:** `frontend/Dockerfile` only copies `/app/dist` to `/usr/share/nginx/html` and does not copy a custom `nginx.conf` with `/api/` proxy rules to `backend:8000`.
  - **Impact:** On a clean `docker compose up --build`, `localhost:8080/api/v1/*` returns `404`.
  - **Recommendation:** Add a `frontend/nginx.conf` with `/api/`, `/api/v1/events/stream`, and `/health/` proxy rules and `COPY` it in `frontend/Dockerfile`.

- **F-03 | Backend Auth Integration & Concurrency Tests Failing (`401 Unauthorized`)**
  - **Component:** Backend Tests (`backend/tests/conftest.py:35,50`, `test_api_workflows.py:53`)
  - **Evidence:** `test_auth_refresh_rotation` failed and 4 tests (`test_optimistic_locking_rejects_lost_update`, `test_partial_unique_index_blocks_double_booking_venue`, `test_score_update_atomic_bracket_progression_and_nrr`, `test_gallery_webp_upload_and_feedback_idempotency`) errored at setup with `401 Unauthorized: INVALID_CREDENTIALS`.
  - **Impact:** Critical concurrency, optimistic locking, bracket progression, and auth rotation tests are not passing against the local DB.
  - **Recommendation:** Align test credentials/fixtures with seeded users or use an isolated test database fixture.

### Medium
- **F-04 | Missing `aiosqlite` in `backend/.venv`**
  - **Component:** Backend Unit Tests (`backend/tests/unit/test_sqlite_schema.py:36`)
  - **Evidence:** `test_sqlite_engine_enforces_foreign_keys` failed with `ModuleNotFoundError: No module named 'aiosqlite'`.
  - **Impact:** SQLite foreign-key enforcement test cannot run in the current `.venv`.
  - **Recommendation:** Add `aiosqlite` to dev/test dependencies.

- **F-05 | Frontend Test Suite Removed**
  - **Component:** Frontend (`frontend/package.json`)
  - **Evidence:** `npm test` outputs `Missing script: "test"`.
  - **Impact:** Zero automated unit/component regression coverage on the frontend.
  - **Recommendation:** Restore Vitest (`"test": "vitest run"`) and add component/API tests.

- **F-06 | Android Release Build Minification Disabled**
  - **Component:** Android (`frontend/android/app/build.gradle:22`)
  - **Evidence:** `minifyEnabled false` in `buildTypes.release`.
  - **Impact:** Larger APK/AAB size and un-obfuscated Java/Kotlin bytecode.
  - **Recommendation:** Enable `minifyEnabled true` and `shrinkResources true` for Play Store release builds.

---

## D. Separate Technical Reports

- **Frontend:** `npm run lint` passes (0 errors, 0 warnings). `npx tsc -b` fails with 3 errors in `calendar.tsx`. `npm run dev` (Vite `v5.4.11` on port `5173`) runs cleanly and proxies `/api`, `/media`, and `/health` to `127.0.0.1:8000`.
- **Backend:** `ruff check .` passes. `pytest -v` has 8 passing tests, 2 failures (`test_auth_refresh_rotation`, `test_sqlite_engine_enforces_foreign_keys`), and 4 setup errors (`INVALID_CREDENTIALS`).
- **API:** All 9 tested GET endpoints (`/health/live`, `/health/ready`, `/api/v1/teams`, `/api/v1/matches`, `/api/v1/tournament/current`, `/api/v1/standings`, `/api/v1/venues`, `/api/v1/gallery`, `/api/v1/announcements`) return HTTP `200`. `/health/ready` confirms `{"status":"ready","checks":{"database":"ok","redis":"ok"}}`.
- **Database:** PostgreSQL 16 (`sziu_cricket`) has 20 tables in `public` and `alembic_version` is at `907f87c6fbc3`.
- **Security:** `/docs` and `/openapi.json` return `404` (disabled). Responses include `x-content-type-options: nosniff` and `x-request-id`.
- **Performance:** All 9 tested API endpoints responded in 1.9ms–30.9ms.
- **Accessibility:** **NOT TESTED** (requires live browser DOM/ARIA/contrast inspection).
- **Docker & Deployment:** `postgres`, `redis`, `backend`, and `frontend` containers are running. `frontend/Dockerfile` lacks `nginx.conf` copy for `/api/` proxying on clean builds.
- **Android APK:** No `.apk` file found in workspace (**NOT TESTED**). `frontend/android/app/build.gradle` and `variables.gradle` show `applicationId "com.kscrt.cricket"`, `minSdkVersion 24`, `compileSdkVersion 36`, `targetSdkVersion 36`, `versionCode 7`, `versionName "1.6"`, `minifyEnabled false`.
- **Google Play Compliance:**
  - `targetSdkVersion 36` meets current Android API level requirements.
  - **NEEDS VERIFICATION / NOT TESTED:** Signed AAB/APK inspection, Data Safety form, privacy policy URL in Play Console, runtime permissions, and Play Console store listing.

---

## E. Final Release Readiness

**Overall Assessment:** **Not ready – issues identified**

### Pre-Release Checklist
- [ ] Fix `calendar.tsx` TypeScript errors (`tsc -b` must pass with 0 errors).
- [ ] Configure `frontend/Dockerfile` + `nginx.conf` to proxy `/api/` to `backend:8000`.
- [ ] Fix failing backend auth/concurrency tests and missing `aiosqlite` dependency.
- [ ] Restore frontend test suite (`npm test`).
- [ ] Build and inspect signed release `.aab`/`.apk` with `minifyEnabled true`.
- [ ] Complete browser responsive (320px–1920px) and WCAG 2.2 AA accessibility audit.
