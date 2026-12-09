# 11 — Deployment and DevOps Architecture

## 1. Environment Topology

Strict parity is maintained across three isolated environments using identical Docker images promoted by immutable SHA digest (`ghcr.io/<org>/sziu-cricket-api:<git-sha>`):

| Environment | Purpose | Infrastructure Footprint | Data & Secrets Policy |
|---|---|---|---|
| **1. Development (`local`)** | Developer workstation coding, schema iteration, local Android emulator testing. | `docker-compose.yml` (`api` with `--reload`, `postgres:16-alpine`, `redis:7.4-alpine`) + Vite HMR (`localhost:5173`). | Seeded exclusively from `scripts/seed_tournament_2026.py`; local `.env` (gitignored). |
| **2. Staging (`staging`)** | Pre-production integration, E2E Playwright checks, migration rehearsal, `k6` load testing, AUSB/KSRCT dry-run. | Single 2–4 vCPU cloud VM running `docker-compose.prod.yml` (Nginx + TLS, FastAPI, Postgres 16, Redis 7). | Synthetic/anonymized staff credentials + official 142-team fixture seed; GitHub Environment `staging` secrets. |
| **3. Production (`production`)** | Live tournament traffic (15 Dec – 28 Dec 2026+) serving Web SPA & Capacitor Android APK users. | Either **Tier 1 Low-Cost Single-Host HA-Backed Stack** or **Tier 2 Multi-Node Auto-Scaled Stack** (compared in Section 6). | Encrypted offsite backups, least-privilege DB roles, strict CORS/TLS, manual GitHub Environment approval gate. |

---

## 2. Hardened Container & Reverse Proxy Configuration

### 2.1 Multi-Stage Production `Dockerfile` Design
- **Builder Stage (`python:3.12-slim-bookworm`):** Installs pinned dependencies from `pyproject.toml` / lockfile into `/opt/venv` using layer caching (`COPY pyproject.toml uv.lock ./` *before* `COPY app ./app`).
- **Runtime Stage (`python:3.12-slim-bookworm`):**
  - Copies only `/opt/venv`, `app/`, `alembic/`, and `alembic.ini` (no compilers, git, or test suites).
  - Creates and runs as unprivileged system user `appuser` (`UID 10001`), read-only root filesystem compatible (`--read-only --tmpfs /tmp`).
  - Entrypoint runs `uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 4 --proxy-headers --limit-concurrency 1000 --timeout-graceful-shutdown 15`.

### 2.2 Nginx Reverse Proxy & TLS Configuration (`deploy/nginx/nginx.conf`)
Nginx serves three critical roles in front of Uvicorn:
1. **TLS 1.2/1.3 Termination & Security Headers:** Automated Let's Encrypt certificates (Certbot / ACME) or Cloudflare Origin CA TLS certificates, HSTS, `nosniff`, and HTTP->HTTPS redirect.
2. **Static SPA & Media Offloading:** Serves compiled React `dist/` (`/` with SPA fallback `try_files $uri /index.html`) and sanitized WebP images (`/media/` with `immutable` / `max-age=86400` cache headers) directly in C at wire speed without touching Python.
3. **Dedicated SSE Streaming Location Block (`/api/v1/events/stream`):**
   ```nginx
   location = /api/v1/events/stream {
       proxy_pass http://fastapi_upstream;
       proxy_http_version 1.1;
       proxy_set_header Connection "";
       proxy_set_header X-Real-IP $remote_addr;
       proxy_set_header X-Request-ID $request_id;
       proxy_buffering off;            # CRITICAL: Flush SSE events immediately
       proxy_cache off;
       gzip off;                       # Prevent gzip buffer stalls on small SSE frames
       proxy_read_timeout 3600s;
   }
   ```

---

## 3. CI/CD Pipeline Architecture (GitHub Actions)

```mermaid
flowchart LR
    PR["Push / Pull Request"] --> Lint["Stage 1: Lint & Typecheck (Ruff, Mypy, ESLint, tsc)"]
    Lint --> Sec["Stage 2: Security Audit (pip-audit, npm audit, Bandit, Secret Scan)"]
    Sec --> Test["Stage 3: Unit + Real PG16 Integration + Migration Round-Trip Tests"]
    Test --> Build["Stage 4: Build Docker Image & Frontend Bundle + Trivy Image Scan"]
    Build -->|Merge to main| StageDeploy["Stage 5: Push to GHCR -> Deploy Staging + Alembic Migrate + Playwright Smoke"]
    StageDeploy --> Gate{"Stage 6: Manual Approval Gate (Production Reviewers)"}
    Gate -->|Approved| PreBackup["Stage 7: Automated Pre-Deploy pg_dump Snapshot"]
    PreBackup --> ProdDeploy["Stage 8: Expand Migration -> Rolling Container Update -> Deep /health/ready Check"]
    ProdDeploy -->|Probe Fails| AutoRollback["Automated Rollback to Previous Image Digest + Alert"]
```

### Zero-Downtime Database Migration Execution
- Migrations are **never** executed inside each Uvicorn worker's startup hook (which causes race conditions when 4–16 workers boot simultaneously!).
- Instead, CI/CD runs a **single ephemeral one-shot migration container** using the `sziu_migrator` DB role (`docker compose run --rm api-migrate alembic upgrade head`) *after* taking a pre-deploy `pg_dump` snapshot and *before* rolling the `sziu_app_runtime` API containers.

---

## 4. Health Checks & Rollback Strategy

### 4.1 Shallow vs. Deep Health Probes
- **Liveness (`GET /health/live`):** Returns `200 OK` in `< 1 ms` as long as the Python asyncio event loop is not deadlocked. Used by Docker `HEALTHCHECK` (`interval=15s, retries=3`) to restart frozen containers without causing mass restarts during a brief DB maintenance blip.
- **Readiness (`GET /health/ready`):** Executes `SELECT 1` on PostgreSQL (`1.5s` timeout) and `PING` on Redis. Used by CI/CD rollout verification and Nginx / Load Balancer upstream health checks—a new container receives zero live traffic until `/health/ready` returns `200 OK`.

### 4.2 Deployment Rollback Runbook (< 2 Minutes MTTR)
1. **Application Rollback (Stateless):** Because all schema migrations follow the **backward-compatible Expand-and-Contract rule**, if a newly deployed release exhibits elevated `5xx` rates or functional regressions, re-tag/re-deploy the previous verified GHCR image digest (`IMAGE_TAG=<prev-sha> docker compose -f docker-compose.prod.yml up -d --no-deps api`). No database restore is needed!
2. **Migration Rollback (If Migration Itself Failed or Corrupted State):**
   - If reversible additive migration: execute `alembic downgrade -1`.
   - If data corruption occurred: put Nginx in `503 Maintenance` mode (`30–90 seconds`), restore the automated **Stage 7 Pre-Deploy `pg_dump` snapshot** via `pg_restore --clean --if-exists`, deploy the previous image digest, verify `/health/ready`, and reopen traffic.

---

## 5. Automated Backups, Restoration Drills & Disaster Recovery

| DR Parameter | Target Objective | Implementation |
|---|---|---|
| **Recovery Point Objective (RPO)** | **<= 5 mins** (Managed PG WAL PITR) / **<= 60 mins** (Hourly encrypted `pg_dump` on VPS) | Cron / systemd timer runs `pg_dump -Fc` hourly during tournament week + continuous WAL archive to offsite Cloudflare R2 / AWS S3 bucket (`30-day` retention). Media volume synced via `rclone` to R2 every 15 mins. |
| **Recovery Time Objective (RTO)** | **<= 15 minutes** | Provision fresh 4-vCPU VM via Infrastructure-as-Code / cloud snapshot, pull GHCR Docker images, restore latest encrypted dump from R2, switch Cloudflare DNS A-record (`TTL: 60s`). |
| **Backup Restoration Testing** | **100% Automated Verification** | `scripts/backup_verify.sh` runs weekly in CI (and mandatory T-48h before Dec 17 tournament start), restoring the latest production backup into an isolated Postgres 16 container and running integrity assertions (`SELECT count(*) FROM matches`, FK checks). *An untested backup is not a backup.* |

---

## 6. Deployment Option Comparison: Low-Cost Initial vs. Scalable Production

We explicitly **reject Kubernetes (EKS/GKE) and Microservices** for this application: running a K8s control plane costs \$75–\$150/month before running a single pod and introduces YAML/networking complexity completely disproportionate to a modular tournament platform.

| Dimension | Option A: **Low-Cost Initial Tournament Deployment** *(Recommended for Launch & <= 1,500 CCU)* | Option B: **Scalable Multi-Node Production Deployment** *(Recommended for 5,000–50,000 CCU Regional Scale)* |
|---|---|---|
| **Compute Topology** | **1× Cloud VPS (`4 vCPU, 8 GB RAM, 160 GB NVMe`)** running Docker Compose (`Nginx`, `2× FastAPI containers × 2 workers`, `PostgreSQL 16`, `Redis 7`, `Prometheus/Grafana`). | **Cloud Load Balancer** + **`2–8× Stateless App VMs` (`4 vCPU, 8 GB`)** running FastAPI + PgBouncer sidecar. |
| **Database & Cache** | Local NVMe PostgreSQL 16 (`shared_buffers=2GB`) + Hourly encrypted offsite R2 backups (`RPO <= 1h`). | **Managed HA PostgreSQL 16** (Primary + Automatic Failover Standby, Continuous PITR `RPO < 5m`) + **Managed Redis HA**. |
| **Media & Static Frontend** | Cloudflare Free CDN + Nginx serving `dist/` & persistent `/media` volume (mirrored to Cloudflare R2). | Cloudflare Pro CDN + Frontend on Vercel/Cloudflare Pages + Media stored directly in **Cloudflare R2** (zero egress fees). |
| **Availability & Deployments** | Rolling 2-container swap on single host (`99.5%` uptime; single-VM hardware failure requires ~15m DR restore). | True multi-AZ zero-downtime rolling deploys (`99.95%+` uptime; survives full node or AZ failure automatically). |
| **Estimated Monthly Cost** | **\$20 – \$45 / month** (or **< \$15** prorated across the active tournament month!) | **\$180 – \$420 / month** |
| **Upgrade Path** | **Seamless:** Because `StorageBackend`, `DATABASE_URL`, and `REDIS_URL` are 100% environment-configured, Option A upgrades to Option B in < 1 hour via `pg_dump`/`pg_restore` with **zero application code changes**. | Ready for 50,000+ CCU by adding app replicas + 1 read replica. |
