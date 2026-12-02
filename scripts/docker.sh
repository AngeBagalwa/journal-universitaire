#!/bin/bash
set -e
sudo apt-get install -y docker.io docker-compose-v2
sudo systemctl enable --now docker
