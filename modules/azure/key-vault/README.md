# Azure Key Vault Module (`modules/azure/key-vault`)

Provisions an **Azure Key Vault** hardened with **Azure RBAC authorization** (`rbac_authorization_enabled = true`), **purge protection**, **soft-delete retention**, and **default-deny network ACLs**.

## Security Model
- **Zero plaintext secrets in Terraform state:** This module provisions only the Key Vault and least-privilege `Key Vault Secrets User` RBAC assignments. Secret payloads are populated out-of-band via Azure CLI, Portal, or CI pipelines.
