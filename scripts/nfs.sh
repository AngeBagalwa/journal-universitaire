#!/bin/bash
set -e
ROLE=$1
if [ "$ROLE" = "server" ]; then
  sudo apt-get install -y nfs-kernel-server
  sudo mkdir -p /srv/backups/journal
  sudo chown -R nobody:nogroup /srv/backups/journal
  sudo chmod 777 /srv/backups/journal
  echo "/srv/backups/journal 192.168.139.10(rw,sync,no_subtree_check)" | sudo tee -a /etc/exports
  sudo exportfs -a
  sudo systemctl restart nfs-kernel-server
elif [ "$ROLE" = "client" ]; then
  sudo apt-get install -y nfs-common
  sudo mkdir -p /mnt/nfs-backups
  echo "192.168.139.20:/srv/backups/journal /mnt/nfs-backups nfs defaults 0 0" | sudo tee -a /etc/fstab
  sudo mount -a || true
fi
