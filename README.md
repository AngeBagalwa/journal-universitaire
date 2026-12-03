# Journal Universitaire — Infrastructure & Déploiement

Ce dépôt contient le code d'infrastructure, les scripts d'administration et la stack applicative du **Journal Universitaire**.

## Architecture & Composants
- **Hyperviseur / Provisionneur :** VMware Workstation 17 & Vagrant
- **Machines Virtuelles :** `srv-prod` (192.168.139.10) et `srv-backup` (192.168.139.20)
- **Services :** Docker Engine, Docker Compose, WordPress, MariaDB 11, NFS

## Arborescence du Projet
- `Vagrantfile` : Définition et provisionnement des VM.
- `docker-compose.yml` : Unité de déploiement WordPress & MariaDB.
- `configs/` : Fichiers de configuration et de durcissement (SSH, OS).
- `scripts/` : Scripts d'initialisation, NFS, sauvegarde et restauration.
- `docs/` : Rapport technique détaillé du projet.

## Déploiement Rapide
```bash
vagrant up