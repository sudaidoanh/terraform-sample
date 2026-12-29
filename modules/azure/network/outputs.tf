output "vnet_id" {
  description = "ID of the Azure Virtual Network."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the Azure Virtual Network."
  value       = azurerm_virtual_network.this.name
}

output "container_apps_subnet_id" {
  description = "ID of the subnet delegated to Azure Container Apps."
  value       = azurerm_subnet.container_apps.id
}

output "database_subnet_id" {
  description = "ID of the subnet delegated to PostgreSQL Flexible Server."
  value       = azurerm_subnet.database.id
}

output "private_endpoints_subnet_id" {
  description = "ID of the subnet reserved for Azure Private Endpoints."
  value       = azurerm_subnet.private_endpoints.id
}

output "nat_gateway_id" {
  description = "ID of the Azure NAT Gateway when enabled."
  value       = var.enable_nat_gateway ? azurerm_nat_gateway.this[0].id : null
}

output "private_dns_zone_ids" {
  description = "Map of Private DNS Zone IDs keyed by service (postgres, key_vault, blob)."
  value       = { for k, z in azurerm_private_dns_zone.this : k => z.id }
}
