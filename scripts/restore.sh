#!/usr/bin/env bash
set -euo pipefail
# Usage: restore.sh <backup name>   (starts with linux- or win-)
NAME=$1
ACCOUNT=startj0ogxfyq
KEY=~/.ssh/azure-hybrid
DIR=$(mktemp -d)
az storage blob download --account-name $ACCOUNT -c backups -n "$NAME" -f "$DIR/$NAME" --auth-mode key --only-show-errors -o none

case $NAME in
  linux-*)
    ssh -i $KEY azureuser@20.235.24.114 'sudo tar -xzf - -C /var/www/html --no-same-owner --no-overwrite-dir' < "$DIR/$NAME" ;;
  win-*)
    scp -i $KEY "$DIR/$NAME" azureuser@20.235.22.117:restore.tar.gz
    ssh -i $KEY azureuser@20.235.22.117 'tar -xzf restore.tar.gz -C C:\inetpub\wwwroot' ;;
  *) echo "Unknown backup name"; exit 1 ;;
esac
rm -rf "$DIR"
echo "Restored $NAME"
