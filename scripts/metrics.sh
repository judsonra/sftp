#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
root=${SFTP_STATE:-./state}
status=0
if docker compose ps --status running --format '{{.Health}}' sftp | grep -qx healthy; then
    status=1
fi
printf 'sftp_healthy %s\nsftp_last_check_seconds %s\n' "$status" "$(date +%s)"
df -P "$root/data" | awk 'NR==2 {sub(/%/,"",$5); print "sftp_disk_used_percent", $5}'
