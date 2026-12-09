#!/usr/bin/env bash
set -euo pipefail

# Automated PostgreSQL logical backup + restoration verification script
BACKUP_DIR="${BACKUP_DIR:-./backups}"
DB_CONTAINER="${DB_CONTAINER:-sziu-postgres}"
DB_USER="${POSTGRES_USER:-sziu_user}"
DB_NAME="${POSTGRES_DB:-sziu_cricket}"
TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
DUMP_FILE="${BACKUP_DIR}/${DB_NAME}_${TIMESTAMP}.dump"

mkdir -p "${BACKUP_DIR}"
echo "[1/3] Creating compressed custom-format dump: ${DUMP_FILE}"
docker exec "${DB_CONTAINER}" pg_dump -U "${DB_USER}" -d "${DB_NAME}" -Fc > "${DUMP_FILE}"

echo "[2/3] Verifying dump integrity via pg_restore --list"
docker exec -i "${DB_CONTAINER}" pg_restore --list < "${DUMP_FILE}" >/dev/null

echo "[3/3] Backup verified successfully ($(du -h "${DUMP_FILE}" | cut -f1))."
