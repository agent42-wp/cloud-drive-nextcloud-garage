#!/usr/bin/env bash
set -euo pipefail

DATE=$(date +%F_%H%M)
NC_DIR="/home/ubuntu/nextcloud"
TMP_DIR="/tmp/nc_backup_${DATE}"
STOR_HOST="100.84.154.117"
SSH_KEY="/home/ubuntu/.ssh/id_ed25519_backup"
S3_BUCKET="nextcloud"
S3_REGION="garage"

mkdir -p "$TMP_DIR"
trap 'rm -rf "$TMP_DIR"' EXIT

# Nạp biến môi trường từ .env (S3_KEY, S3_SECRET)
set -a
source "${NC_DIR}/.env"
set +a

# 1. Dump PostgreSQL và lấy config.php từ Nextcloud
docker compose -f "${NC_DIR}/compose.yaml" exec -T db \
  sh -c 'pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB"' | gzip > "${TMP_DIR}/nextcloud_db.sql.gz"
docker compose -f "${NC_DIR}/compose.yaml" exec -T app \
  cat /var/www/html/config/config.php > "${TMP_DIR}/config.php"

# 2. Đẩy bản sao DB + config sang stor01 qua Tailscale và giữ 7 ngày gần nhất
rsync -az -e "ssh -i ${SSH_KEY}" "${TMP_DIR}/" "ubuntu@${STOR_HOST}:/srv/backups/app01/${DATE}/"
ssh -i "${SSH_KEY}" "ubuntu@${STOR_HOST}" \
  "find /srv/backups/app01 -mindepth 1 -maxdepth 1 -type d -mtime +7 -exec rm -rf {} +"

# 3. Đồng bộ bản sao tệp người dùng từ Garage S3 (stor01) về máy app01
docker run --rm --network host \
  -e AWS_ACCESS_KEY_ID="${S3_KEY}" \
  -e AWS_SECRET_ACCESS_KEY="${S3_SECRET}" \
  -e AWS_DEFAULT_REGION="${S3_REGION}" \
  -e AWS_REQUEST_CHECKSUM_CALCULATION="when_required" \
  -e AWS_RESPONSE_CHECKSUM_VALIDATION="when_required" \
  -v /srv/backups/garage-s3:/backup \
  amazon/aws-cli s3 sync "s3://${S3_BUCKET}" /backup \
  --endpoint-url "http://10.10.20.20:3900" --delete

echo "[$(date)] Backup hoan tat: ${DATE}"
