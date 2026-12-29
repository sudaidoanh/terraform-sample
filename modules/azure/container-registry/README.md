# Azure Container Registry Module (`modules/azure/container-registry`)

Provisions a hardened **Azure Container Registry (ACR)** with admin credentials disabled (`admin_enabled = false`), anonymous pull disabled, Premium untagged manifest retention, and scoped **AcrPull** RBAC assignments for Managed Identities (Azure counterpart to `modules/ecr`).
