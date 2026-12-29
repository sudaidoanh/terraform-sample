#!/usr/bin/env bash
set -euo pipefail

# One-time bootstrap script for an encrypted Azure Blob Storage Terraform remote state backend.
# Compatible with macOS, Linux, and Windows (Git Bash / WSL).

RESOURCE_GROUP=""
STORAGE_ACCOUNT=""
CONTAINER_NAME="tfstate"
LOCATION="southeastasia"

usage() {
  cat <<'EOF'
Usage: ./scripts/bootstrap-azure-backend.sh -g <resource-group> -s <storage-account> [-c <container>] [-l <location>]

Options:
  -g, --resource-group   Azure Resource Group name (required)
  -s, --storage-account  Globally unique Storage Account name, 3-24 lowercase alphanumeric (required)
  -c, --container        Private blob container name (default: tfstate)
  -l, --location         Azure region (default: southeastasia)
  -h, --help             Show this help message

Example:
  ./scripts/bootstrap-azure-backend.sh \
    --resource-group your-org-tfstate-rg \
    --storage-account yourorgtfstatest01 \
    --location southeastasia
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -g|--resource-group)
      RESOURCE_GROUP="${2:-}"
      shift 2
      ;;
    -s|--storage-account)
      STORAGE_ACCOUNT="${2:-}"
      shift 2
      ;;
    -c|--container)
      CONTAINER_NAME="${2:-}"
      shift 2
      ;;
    -l|--location)
      LOCATION="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown argument '$1'" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "$RESOURCE_GROUP" || -z "$STORAGE_ACCOUNT" ]]; then
  echo "Error: --resource-group and --storage-account are required." >&2
  usage >&2
  exit 1
fi

if ! command -v az >/dev/null 2>&1; then
  echo "Error: Azure CLI ('az') is required but was not found in PATH." >&2
  exit 1
fi

echo "==> Creating Resource Group '${RESOURCE_GROUP}' in '${LOCATION}'..."
az group create \
  --name "$RESOURCE_GROUP" \
  --location "$LOCATION" >/dev/null

echo "==> Creating hardened Storage Account '${STORAGE_ACCOUNT}' (TLS 1.2, HTTPS-only, Entra ID auth)..."
az storage account create \
  --name "$STORAGE_ACCOUNT" \
  --resource-group "$RESOURCE_GROUP" \
  --location "$LOCATION" \
  --sku Standard_ZRS \
  --kind StorageV2 \
  --https-only true \
  --min-tls-version TLS1_2 \
  --allow-blob-public-access false \
  --allow-shared-key-access false >/dev/null

echo "==> Enabling blob versioning and 14-day soft delete..."
az storage account blob-service-properties update \
  --account-name "$STORAGE_ACCOUNT" \
  --resource-group "$RESOURCE_GROUP" \
  --enable-versioning true \
  --enable-delete-retention true \
  --delete-retention-days 14 >/dev/null

echo "==> Creating private blob container '${CONTAINER_NAME}'..."
az storage container create \
  --name "$CONTAINER_NAME" \
  --account-name "$STORAGE_ACCOUNT" \
  --auth-mode login \
  --public-access off >/dev/null

cat <<EOF

Done! Configure environments/azure-<staging|production>/backend.hcl with:
  resource_group_name  = "${RESOURCE_GROUP}"
  storage_account_name = "${STORAGE_ACCOUNT}"
  container_name       = "${CONTAINER_NAME}"
  key                  = "azure-staging/terraform.tfstate"
  use_azuread_auth     = true
EOF
