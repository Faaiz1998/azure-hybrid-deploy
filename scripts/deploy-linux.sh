#!/usr/bin/env bash
set -euo pipefail
PKG=$1
VERSION=$2
WEB=/var/www/html
BACKUP=$(mktemp -d)
cp -r "$WEB/." "$BACKUP/"
sudo tar -xzf "$PKG" -C "$WEB" --no-same-owner --no-overwrite-dir
if curl -fsS http://localhost/ | grep -qF "version $VERSION<" &&
   curl -fsS http://localhost/health.txt | grep -qx ok; then
  echo "Linux healthy on $VERSION"
else
  sudo cp -r "$BACKUP/." "$WEB/"
  echo "Linux health check failed, rolled back"
  exit 1
fi
