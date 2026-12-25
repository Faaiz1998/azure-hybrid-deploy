#!/usr/bin/env bash
set -euo pipefail
sudo apt-get update -q
sudo apt-get install -y -q nginx
sudo systemctl enable --now nginx
