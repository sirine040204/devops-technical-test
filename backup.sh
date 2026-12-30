#!/bin/bash

set -euo pipefail

#get the project directory (where this script is located)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

#create the backup directory inside the project
BACKUP_DIR="$SCRIPT_DIR/backups"
mkdir -p "$BACKUP_DIR"

#generate backup filename
DATE=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="$BACKUP_DIR/backup_$DATE.sql.gz"

#export and compress PostgreSQL database
docker exec postgres_db sh -c 'pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB"' | gzip > "$BACKUP_FILE"

echo "Backup created: $BACKUP_FILE"

#keep only the 7 most recent backups
mapfile -t OLD_BACKUPS < <(ls -1t "$BACKUP_DIR"/backup_*.sql.gz 2>/dev/null | tail -n +8)

if [ "${#OLD_BACKUPS[@]}" -gt 0 ]; then
    rm -- "${OLD_BACKUPS[@]}"
    echo "Old backups deleted."
fi

echo "Backup process completed."