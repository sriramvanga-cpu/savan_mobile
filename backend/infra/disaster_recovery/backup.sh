#!/bin/bash
# Savaan Disaster Recovery - Automated Backup Script
# Scheduled cron job: Runs daily at 02:00 AM UTC.

set -e

BACKUP_DIR="/tmp/savaan_backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
DB_BACKUP_FILE="savaan_db_backup_${TIMESTAMP}.sql"
GCS_BUCKET="gs://savaan-prod-backups-bucket"

echo "[$(date)] Starting Savaan database backup process..."
mkdir -p "$BACKUP_DIR"

# 1. Dump database relational tables from Postgres HA Service
pg_dump -h postgres-ha-service.savaan-core.svc.cluster.local -U savaan_admin -d savaan_prod -F c -b -v -f "${BACKUP_DIR}/${DB_BACKUP_FILE}"

# 2. Package configuration keys and telemetry profiles
tar -czf "${BACKUP_DIR}/configs_${TIMESTAMP}.tar.gz" -C /workspace/backend/app/infrastructure/config .env || true

# 3. Synchronize backups to remote geographic Google Cloud Storage bucket
echo "[$(date)] Syncing backups to Google Cloud Storage bucket: ${GCS_BUCKET}"
gsutil cp "${BACKUP_DIR}/${DB_BACKUP_FILE}" "${GCS_BUCKET}/db/"
gsutil cp "${BACKUP_DIR}/configs_${TIMESTAMP}.tar.gz" "${GCS_BUCKET}/configs/"

# 4. Clean local temporary directories
rm -rf "$BACKUP_DIR"

echo "[$(date)] Savaan Disaster Recovery backup completed successfully."
