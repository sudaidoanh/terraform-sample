# Azure Network Module (`modules/azure/network`)

Provisions a segmented **Azure Virtual Network (VNet)** with delegated subnets for **Azure Container Apps** and **PostgreSQL Flexible Server**, a dedicated **Private Endpoints** subnet protected by a least-privilege **Network Security Group (NSG)**, an optional **Standard NAT Gateway**, and linked **Private DNS Zones**.

## Key Defaults
- Explicit CIDR `validation` blocks on all address prefixes.
- Subnet delegation for `Microsoft.App/environments` and `Microsoft.DBforPostgreSQL/flexibleServers`.
- Deny-all-other-inbound NSG rule on the private endpoints subnet.
- Private DNS Zones (`privatelink.postgres.database.azure.com`, `privatelink.vaultcore.azure.net`, `privatelink.blob.core.windows.net`) automatically linked to the VNet.
