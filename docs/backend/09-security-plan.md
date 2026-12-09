# 09 — Security Architecture (OWASP API Security Compliant)

## 1. Threat Model & Remediation of Existing Vulnerabilities

Before adding new capabilities, the backend architecture systematically eliminates every security vulnerability identified in `01-project-analysis.md`:

| Existing Vulnerability in Repo | Severity | Architectural Remediation |
|---|---|---|
| `VITE_ADMIN_PASSWORD_HASH` unsalted SHA-256 exposed in client JS bundle (`src/lib/adminAuth.ts`) | **CRITICAL** | Remove `VITE_ADMIN_PASSWORD_HASH` completely. Store per-user salted **Argon2id** hashes exclusively in PostgreSQL `users.password_hash`. |
| Client-side `sessionStorage['admin_session_v1']` authorization bypass | **CRITICAL** | Enforce cryptographic **JWT Bearer verification + RBAC role dependencies** on every non-public FastAPI endpoint. Client UI flags only control button visibility, never data access. |
| Client-side `sessionStorage` brute-force counter easily cleared | **HIGH** | Dual-layer **server-side rate limiting** (Redis IP sliding window `5/min`) + persistent PostgreSQL account lockout (`users.failed_login_attempts >= 5` -> `locked_until = now() + 15 min`). |
| `android/app/release.keystore` tracked in workspace & `.env` missing from root `.gitignore` | **HIGH** | Uncomment `*.keystore` / `*.jks` in `android/.gitignore`, add `.env`, `.env.*`, `!.env.example` to root `.gitignore`, rotate production Android signing key into GitHub Actions Encrypted Secrets, and purge git history if previously pushed. |
| Raw image Data-URLs & unvalidated `mapLink` strings (`ManageGallery.tsx`, `Venue.tsx`) | **MEDIUM-HIGH** | Inspect file magic bytes, reject `.svg`/HTML uploads, re-encode via Pillow to strip payloads/EXIF, and enforce `https://` scheme validation on all external URLs (blocking `javascript:` / `data:` XSS URIs). |

---

## 2. OWASP API Security Top 10 (2023) Control Mapping

| OWASP Risk | Control Implemented in This Architecture |
|---|---|
| **API1: Broken Object Level Authorization (BOLA)** | UUIDv7 primary keys prevent sequential enumeration where sensitive; `SCORER` role enforces **resource-level ground check** (`match.venue_id == current_user.assigned_venue_id` when `assigned_venue_id` is set). |
| **API2: Broken Authentication** | Argon2id (`m=64 MiB, t=3, p=4`), 15-min short-lived access JWTs, rotating 7-day refresh tokens with `family_id` replay/theft revocation, server-side IP + account lockout. |
| **API3: Broken Object Property Level Authorization (Mass Assignment)** | Separate strict Pydantic v2 Input vs. Output schemas (`MatchScoreUpdateInput` vs. `MatchScheduleAdminInput` vs. `MatchResponseDTO`) with `extra="forbid"`. ORM models are never bound directly from request JSON. |
| **API4: Unrestricted Resource Consumption** | Nginx `client_max_body_size` (`64 KB` JSON / `6 MB` media), strict pagination caps (`limit <= 200`), Redis sliding-window rate limits per endpoint tier, Pillow decompression-bomb limit (`Image.MAX_IMAGE_PIXELS = 25_000_000`), PostgreSQL `statement_timeout = 5s`. |
| **API5: Broken Function Level Authorization (BFLA)** | Explicit `Depends(require_roles(Role.TOURNAMENT_ADMIN, Role.SUPER_ADMIN))` router/endpoint guards; default-deny posture tested via automated RBAC matrix test suite covering every `(endpoint, role)` pair. |
| **API6: Unrestricted Access to Sensitive Business Flows** | Public `POST /api/v1/feedback` protected by `5 req/10 min/IP` rate limit, `Idempotency-Key`, honeypot field check, and length bounds to prevent spam flooding of the Organizing Committee inbox. |
| **API7: Server-Side Request Forgery (SSRF)** | Backend **never fetches user-supplied URLs** (`map_link` is validated as an `https://` string for client navigation only; gallery/venue photos accept binary `multipart/form-data` file uploads rather than arbitrary remote image URLs). |
| **API8: Security Misconfiguration** | Strict CORS allowlist, `HttpOnly; Secure; SameSite=Strict` cookies, hardened HTTP headers, OpenAPI `/docs` disabled in production, non-root Docker user, zero stack traces in error responses. |
| **API9: Improper Inventory Management** | Single versioned prefix `/api/v1/`, automated OpenAPI schema diff check in CI, dead Supabase client removed. |
| **API10: Unsafe Consumption of APIs** | Minimal external integrations; any future webhook/SMS integration enforces TLS verification, strict timeouts, and Pydantic response validation. |

---

## 3. Authentication, Password Hashing & Token Rotation

### 3.1 Password Security (Argon2id)
- **Algorithm:** Argon2id (`pwdlib` / `argon2-cffi`) configured per OWASP Password Storage Cheat Sheet:
  - Memory cost: `65536 KiB` (`64 MiB`)
  - Time cost (iterations): `3`
  - Parallelism: `4`
  - Salt: `16 bytes` CSPRNG unique per password
- **Password Policy:** Minimum `12` characters, maximum `128` characters (preventing CPU DoS via multi-megabyte password inputs), checked against common breached tournament/institution passwords (`ksrct@123`, `admin123`, `cricket2026`).

### 3.2 JWT Access & Refresh Token Lifecycle
1. **Access Token (`15 minutes` TTL):**
   - Signed with `HS256` (256-bit CSPRNG secret) or `EdDSA`/`RS256` keypair, explicit algorithm allowlist (`algorithms=["HS256"]` — rejecting `alg: none`).
   - Minimal claims: `sub` (`user.id`), `role`, `venue_id` (nullable), `iat`, `exp`, `iss` (`"sziu-cricket-api"`), `aud` (`"sziu-cricket-client"`), `jti`.
   - Never contains PII, email, or password hashes.
2. **Refresh Token (`7 days` TTL, Rotating with Reuse Detection):**
   - `32-byte` (`256-bit`) `secrets.token_urlsafe(32)` opaque token; only its **SHA-256 hash** is stored in `refresh_tokens.token_hash` (so a read-only database backup leak still cannot forge active sessions!).
   - Delivered in `Set-Cookie: sziu_refresh_token=...; HttpOnly; Secure; SameSite=Strict; Path=/api/v1/auth`.
   - On every `/api/v1/auth/refresh`, the token is rotated within the same `family_id`. If an already-used token is presented again, **all tokens sharing that `family_id` are immediately revoked** and a `SECURITY_REFRESH_TOKEN_REUSE` audit event is logged.

---

## 4. Authorization (RBAC & Resource-Level Scope)

| Resource / Action | `PUBLIC` | `SCORER` | `TOURNAMENT_ADMIN` | `SUPER_ADMIN` |
|---|:---:|:---:|:---:|:---:|
| Read public tournament data & SSE stream | Allow | Allow | Allow | Allow |
| Submit rate-limited `/api/v1/feedback` | Allow | Allow | Allow | Allow |
| Update match live score, winner, PoM (`PATCH /matches/{id}/score`) | Deny | **Allow (Assigned Ground / Session Only)** | Allow (All Grounds) | Allow (All Grounds) |
| Create/reschedule matches, assign daily grounds (`G1`–`G13`) | Deny | Deny | Allow | Allow |
| Manage teams, venues, announcements, gallery, rules, logistics | Deny | Deny | Allow | Allow |
| Triage & resolve participant feedback | Deny | Deny | Allow | Allow |
| Delete teams/matches, manage staff accounts, view `/audit-logs` | Deny | Deny | Deny | **Allow** |

---

## 5. SQL Injection, XSS, CSRF & Input Hardening

1. **SQL Injection Prevention:**
   - 100% of queries execute via **SQLAlchemy 2.0 ORM / Core bound parameters** (`asyncpg` `$1, $2` binary protocol). String concatenation or f-strings in `text()` SQL are strictly banned and enforced via `ruff` security rule `S608` (`bandit`).
2. **XSS Mitigation:**
   - All API responses explicitly set `Content-Type: application/json; charset=utf-8` and `X-Content-Type-Options: nosniff`.
   - Pydantic validators strip ASCII control characters (`\x00-\x08\x0B\x0C\x0E-\x1F`), reject `<script>` / HTML tags in plain-text fields (`name`, `caption`, `title`, `player_of_match`), and validate URLs (`map_link`, `logo_url`) to allow **only** `https://` schemes (or relative `/media/...` paths), preventing `<a href="javascript:...">` DOM XSS in React!
   - Uploaded media files are served from `/media/` with forced `Content-Disposition: inline` on verified `image/webp` MIME types only, plus `Content-Security-Policy: default-src 'none'; img-src 'self'` on the `/media/` location block.
3. **CSRF Protection:**
   - State-changing endpoints (`POST`, `PATCH`, `DELETE`) require `Authorization: Bearer <jwt>` in an HTTP header (which browsers never attach automatically across origins, making standard API mutations immune to CSRF).
   - Cookie-consuming `/api/v1/auth/refresh` and `/api/v1/auth/logout` enforce `SameSite=Strict` **plus** server-side `Origin` / `Referer` header validation against `CORS_ORIGINS` (and double-submit `X-CSRF-Token` when `SameSite=Lax` is used across subdomains).

---

## 6. Transport Security, Headers, Secrets & Least-Privilege DB Access

### 6.1 HTTPS/TLS & Security Headers (Nginx + FastAPI)
- Enforce **TLS 1.2 & TLS 1.3 only** with strong AEAD cipher suites and HTTP->HTTPS `301` redirect.
- Mandatory response headers:
  - `Strict-Transport-Security: max-age=63072000; includeSubDomains; preload`
  - `X-Content-Type-Options: nosniff`
  - `X-Frame-Options: DENY`
  - `Referrer-Policy: strict-origin-when-cross-origin`
  - `Permissions-Policy: camera=(), microphone=(), geolocation=()`
  - `Content-Security-Policy` (SPA): `default-src 'self'; connect-src 'self' https://api.sziu-cricket.ksrct.ac.in; img-src 'self' https://images.unsplash.com https: data:; style-src 'self' 'unsafe-inline'; script-src 'self'; frame-ancestors 'none'; base-uri 'self';`

### 6.2 Environment, Secret Management & Least-Privilege PostgreSQL Roles
- **Fail-Fast Secret Validation:** `app/core/config.py` (`pydantic-settings`) refuses to boot in `staging`/`production` if `JWT_SECRET_KEY` is `< 32 bytes`, matches example placeholders, or `DEBUG=True`.
- **Two Separate PostgreSQL Roles (Principle of Least Privilege):**
  1. `sziu_migrator`: Used **only** during CI/CD `alembic upgrade head` (`CREATE`, `ALTER`, `INDEX` privileges on `public` schema).
  2. `sziu_app_runtime`: Used by live FastAPI containers. Granted **only** `SELECT, INSERT, UPDATE, DELETE` on application tables, **zero DDL (`DROP`/`TRUNCATE`/`ALTER`)**, **no `SUPERUSER`**, and **only `SELECT, INSERT` (no `UPDATE` or `DELETE`!) on `audit_logs`**, making the security audit trail cryptographically/relationally tamper-resistant even if an application bug occurs!

### 6.3 Dependency Scanning & Security Audit Logging
- **CI Supply-Chain Gates:** `pip-audit` (Python CVEs), `npm audit --audit-level=high` (Frontend CVEs), `ruff check --select S` (Bandit SAST), and `Trivy` (Docker container image OS + library scan) run on every pull request.
- **Security Audit Events Logged (`audit_logs`):** `AUTH_LOGIN_SUCCESS`, `AUTH_LOGIN_FAILED`, `AUTH_ACCOUNT_LOCKED`, `AUTH_REFRESH_REUSE_DETECTED`, `USER_ROLE_CHANGED`, `MATCH_SCORE_UPDATED`, `BRACKET_ADVANCED`, `MATCH_RESULT_OVERRIDDEN`, `ANNOUNCEMENT_PUBLISHED`, `GALLERY_UPLOADED`, `RULES_MODIFIED`. Passwords, tokens, and cookies are **never** written to `audit_logs` or stdout logs.
