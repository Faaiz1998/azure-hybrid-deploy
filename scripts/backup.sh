#!/usr/bin/env bash
set -euo pipefail
ACCOUNT=startj0ogxfyq
L=azureuser@20.235.24.114
W=azureuser@20.235.22.117
KEY=~/.ssh/azure-hybrid
STAMP=$(date +%Y%m%d-%H%M%S)
DIR=$(mktemp -d)

ssh -i $KEY $L 'tar -czf - -C /var/www/html .' > "$DIR/linux-$STAMP.tar.gz"
ssh -i $KEY $W 'tar -czf backup.tar.gz -C C:\inetpub\wwwroot .'
scp -i $KEY $W:backup.tar.gz "$DIR/win-$STAMP.tar.gz"

az storage container create --account-name $ACCOUNT -n backups --auth-mode key --only-show-errors -o none
for f in "$DIR"/*.tar.gz; do
  az storage blob upload --account-name $ACCOUNT -c backups -f "$f" -n "$(basename "$f")" --auth-mode key --only-show-errors -o none
  echo "Backed up $(basename "$f")"
done
rm -rf "$DIR"
