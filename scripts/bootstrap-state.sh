#!/usr/bin/env bash
set -euo pipefail
RG=rg-tfstate
LOCATION=centralindia
SA="tfstate$(openssl rand -hex 5)"

az provider register --namespace Microsoft.Storage --wait
az group create -n "$RG" -l "$LOCATION" -o none
az storage account create -n "$SA" -g "$RG" -l "$LOCATION" \
  --sku Standard_LRS --min-tls-version TLS1_2 \
  --allow-blob-public-access false -o none
SA_ID=$(az storage account show -n "$SA" -g "$RG" --query id -o tsv)
az role assignment create --role "Storage Blob Data Contributor" \
  --assignee "$(az ad signed-in-user show --query id -o tsv)" \
  --scope "$SA_ID" -o none
az storage container-rm create --storage-account "$SA" -g "$RG" -n tfstate -o none

cat > "$(dirname "$0")/../terraform/backend.hcl" <<CONF
resource_group_name  = "$RG"
storage_account_name = "$SA"
container_name       = "tfstate"
key                  = "hybrid.tfstate"
use_azuread_auth     = true
CONF
echo "Created storage account $SA"
