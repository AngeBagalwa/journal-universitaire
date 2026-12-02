#!/bin/bash
set -e
TS=$(date +%F_%H%M)
mkdir -p /mnt/nfs-backups
sudo docker exec journal-db pg_dump -U journal_user journal_universitaire > /mnt/nfs-backups/db_${TS}.sql
tar -czf /mnt/nfs-backups/app_${TS}.tar.gz -C /opt/journal-universitaire .
find /mnt/nfs-backups -type f -mtime +7 -delete
