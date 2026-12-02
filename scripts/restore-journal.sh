#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="${BACKUP_DIR:-/mnt/nfs-backups}"
COMPOSE_DIR="${COMPOSE_DIR:-/vagrant}"
DB_CONTAINER="${DB_CONTAINER:-journal-db}"
WP_CONTAINER="${WP_CONTAINER:-journal-wp}"
WP_VOLUME="${WP_VOLUME:-journal-universitaire_wp_data}"

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <TIMESTAMP_YYYY-MM-DD_HHMM>"
  echo "Exemples disponibles dans $BACKUP_DIR :"
  ls -1 "$BACKUP_DIR"/journal_db_*.sql 2>/dev/null || true
  exit 1
fi

TS="$1"
SQL_FILE="$BACKUP_DIR/journal_db_${TS}.sql"
WP_ARCHIVE="$BACKUP_DIR/journal_wp_${TS}.tar.gz"
SHA_FILE="$BACKUP_DIR/journal_${TS}.sha256"

mountpoint -q "$BACKUP_DIR" || { echo "Erreur : $BACKUP_DIR n'est pas monté."; exit 1; }
[ -f "$SQL_FILE" ] || { echo "Erreur : $SQL_FILE introuvable."; exit 1; }
[ -f "$WP_ARCHIVE" ] || { echo "Erreur : $WP_ARCHIVE introuvable."; exit 1; }

if [ -f "$SHA_FILE" ]; then
  (cd "$BACKUP_DIR" && sha256sum -c "$(basename "$SHA_FILE")")
fi

cd "$COMPOSE_DIR"
docker compose stop wordpress
docker exec -i "$DB_CONTAINER" sh -c 'exec mariadb -u"$MARIADB_USER" -p"$MARIADB_PASSWORD" "$MARIADB_DATABASE"' < "$SQL_FILE"
docker run --rm \
  -v "${WP_VOLUME}:/target" \
  -v "$BACKUP_DIR:/backup:ro" \
  alpine sh -c "rm -rf /target/* && tar -xzf /backup/$(basename "$WP_ARCHIVE") -C /target"
docker compose up -d
echo "Restauration terminée pour le point : $TS"