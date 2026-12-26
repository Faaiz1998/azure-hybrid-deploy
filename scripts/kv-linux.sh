#!/usr/bin/env bash
set -euo pipefail
VAULT=$1
json() { python3 -c "import json,sys;print(json.load(sys.stdin)['$1'],end='')"; }
TOKEN=$(curl -fsS -H Metadata:true "http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fvault.azure.net" | json access_token)
TMP=$(mktemp)
curl -fsS -H "Authorization: Bearer $TOKEN" "https://$VAULT.vault.azure.net/secrets/site-key?api-version=7.4" | json value > "$TMP"
sudo install -m 600 "$TMP" /etc/ssl/private/site.key
rm "$TMP"
sudo nginx -t
sudo systemctl reload nginx
echo "Linux key loaded from Key Vault"
