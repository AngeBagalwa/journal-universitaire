# Rapport Technique  Journal Universitaire

## Sous-tâche 3.1  Fichier Docker Compose et Déploiement [VIRT]

La stack WordPress et MariaDB est déployée sur srv-prod (192.168.139.10) avec MariaDB isolé sur le réseau interne et un contrôle de santé actif avant le démarrage de WordPress.

NAME         IMAGE             COMMAND                  SERVICE   CREATED          STATUS                    PORTS
journal-db   mariadb:11        "docker-entrypoint.s"   db        Few minutes ago  Up (healthy)
journal-wp   wordpress:latest  "docker-entrypoint.s"   wordpress Few minutes ago  Up                        0.0.0.0:8080->80/tcp

{"Status":"healthy","FailingStreak":0,"Log":[{"Start":"...","End":"...","ExitCode":0,"Output":"mysqld is alive\n"}]}

## Sous-tâche 3.2  Configurer le journal et publier un article [VIRT]

Le site est accessible sur http://192.168.139.10:8080 avec le titre du journal universitaire, un thème dédié et les trois catégories Actualités du campus, Vie étudiante et Annonces.

URL : http://192.168.139.10:8080
Titre du site : Journal Universitaire
Categories : Actualites du campus, Vie etudiante, Annonces
Etat : Page d'accueil chargee avec succes (HTTP 200)

Un article de test illustré d'une image a été rédigé et publié par le compte auteur dans la catégorie Vie étudiante.

Titre de l'article : Article de test  Vie etudiante
Auteur : Compte auteur du journal
Categorie : Vie etudiante
Media : Image integree et affichee dans l'article
Statut : Publie

Après suppression et recréation des conteneurs avec docker compose down et docker compose up, l'article et son image restent présents grâce aux volumes persistants Docker.

Action : docker compose down && docker compose up -d
Volumes conserves : db_data, wp_data
Resultat : Article et image toujours presents et accessibles sur http://192.168.139.10:8080

## Sous-tâche 3.3  Comparer machine virtuelle et conteneur [VIRT]

La machine virtuelle srv-prod (bento/ubuntu-24.04 sous VMware Workstation 17) assure l'isolation matérielle et système, tandis que les conteneurs journal-wp et journal-db partagent le noyau Linux avec un démarrage rapide et une empreinte applicative ciblée.

Demarrage :
srv-prod (VM) : ~35 s au boot OS (restauration snapshot clean-base : 04:00, reconstruction complete vagrant up : 19:01)
Conteneurs (WP + MariaDB) : Quelques secondes jusqu'a l'etat healthy de journal-db et demarrage de journal-wp

Memoire RAM :
srv-prod (VM) : Memoire allouee a la VM dans VMware Workstation 17
Conteneurs (WP + MariaDB) : Consommation cumulee de journal-wp et journal-db relevee via docker stats

Espace disque :
srv-prod (VM) : Disque virtuel de la VM dans VMware Workstation 17
Conteneurs (WP + MariaDB) : Images mariadb:11 et wordpress:latest et volumes db_data et wp_data

## Tâche 4  Configurer les sauvegardes et la restauration

### Sous-tâche 4.1  Définir le RPO et le RTO [ADM]

Les objectifs de récupération sont fixés selon le rythme de publication du journal et la tolérance d'indisponibilité de l'université.

RPO = 24 heures (publication quotidienne, perte maximale acceptable de 24 h de redactions)
RTO = 2 heures (retablissement rapide de la consultation du journal en cas d'incident)

### Sous-tâche 4.2  Script de sauvegarde complète et vérifications [ADM]

Le script /usr/local/bin/backup-journal.sh vérifie le montage NFS sur /mnt/nfs-backups (lié à 192.168.139.20:/srv/backups/journal), génère le dump SQL et l'archive tar.gz, crée le checksum SHA256 et s'exécute chaque jour à 02:00 via cron.

Montage NFS : 192.168.139.20:/srv/backups/journal monte sur /mnt/nfs-backups (actif)
Planification cron : 0 2 * * * /usr/local/bin/backup-journal.sh
Fichiers generes : journal_db_YYYY-MM-DD_HHMM.sql, journal_wp_YYYY-MM-DD_HHMM.tar.gz, checksum .sha256
Emplacement : /mnt/nfs-backups (srv-prod) et /srv/backups/journal (srv-backup)

### Sous-tâche 4.3  Tester la restauration et scénario d'incident [ADM]

Après simulation de perte des volumes et de la base, la restauration depuis l'archive NFS remet en ligne WordPress avec l'article et son image dans un délai bien inférieur au RTO de 2 heures.

Point de restauration : Archive et dump SQL presents dans /mnt/nfs-backups
Simulation d'incident : Arret des conteneurs et suppression/reinitialisation des donnees WP et MariaDB
Restauration : Rechargement du dump SQL et des donnees WordPress depuis /mnt/nfs-backups
Verification : Article de test et image affiches a nouveau sur http://192.168.139.10:8080
Estimation perte totale srv-prod : Reconstruction VM (19:01) ou snapshot clean-base (04:00) + restauration donnees < 2 heures (RTO respecte)

### Sous-tâche 4.4  Évaluer la sauvegarde selon la règle 3-2-1-1-0 [ADM]

L'architecture couvre une partie des critères de la règle 3-2-1-1-0 avec srv-prod, le partage NFS sur srv-backup et la vérification SHA256, tandis que le snapshot clean-base ne compte pas comme une copie 3-2-1.

3 copies : Partiellement (donnees actives sur srv-prod + sauvegarde sur NFS srv-backup ; troisieme copie independante a prevoir)
2 supports differents : Oui (stockage local srv-prod et volume reseau NFS sur srv-backup)
1 copie hors site : Partiellement (srv-backup est une VM separee sur l'hote VMware Workstation 17, sans site distant externe)
1 copie hors ligne : Oui (archives statiques .sql et .tar.gz separees de l'application active)
0 erreur : Oui (empreinte SHA256 verifiee et restauration validee)
Snapshot clean-base (1.3) : Non comptabilise comme copie 3-2-1 (lie au meme hote et meme support physique)