<#
.SYNOPSIS
  One-time bootstrap script for an encrypted Azure Blob Storage Terraform remote state backend.
.EXAMPLE
  .\scripts\bootstrap-azure-backend.ps1 -ResourceGroup "your-org-tfstate-rg" -StorageAccount "yourorgtfstatest01" -Location "southeastasia"
#>
param(
  [Parameter(Mandatory = $true)]
  [string]$ResourceGroup,

  [Parameter(Mandatory = $true)]
  [string]$StorageAccount,

  [string]$ContainerName = "tfstate",
  [string]$Location = "southeastasia"
)

$ErrorActionPreference = "Stop"

Write-Host "==> Creating Resource Group '$ResourceGroup' in '$Location'..."
az group create --name $ResourceGroup --location $Location | Out-Null

Write-Host "==> Creating hardened Storage Account '$StorageAccount' (TLS 1.2, HTTPS-only, no public blob access)..."
az storage account create `
  --name $StorageAccount `
  --resource-group $ResourceGroup `
  --location $Location `
  --sku Standard_ZRS `
  --kind StorageV2 `
  --https-only true `
  --min-tls-version TLS1_2 `
  --allow-blob-public-access false `
  --allow-shared-key-access false | Out-Null

Write-Host "==> Enabling blob versioning and 14-day soft delete..."
az storage account blob-service-properties update `
  --account-name $StorageAccount `
  --resource-group $ResourceGroup `
  --enable-versioning true `
  --enable-delete-retention true `
  --delete-retention-days 14 | Out-Null

Write-Host "==> Creating private blob container '$ContainerName' using Entra ID auth..."
az storage container create `
  --name $ContainerName `
  --account-name $StorageAccount `
  --auth-mode login `
  --public-access off | Out-Null

Write-Host "Done! Configure environments/azure-*/backend.hcl with:"
Write-Host "  resource_group_name  = `"$ResourceGroup`""
Write-Host "  storage_account_name = `"$StorageAccount`""
Write-Host "  container_name       = `"$ContainerName`""
Write-Host "  use_azuread_auth     = true"
