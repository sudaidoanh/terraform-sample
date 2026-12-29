output "resource_group_name" {
  description = "Azure Resource Group name."
  value       = azurerm_resource_group.this.name
}

output "api_fqdn" {
  description = "HTTPS FQDN of the production Container App API."
  value       = module.container_apps.app_fqdns["api"]
}

output "postgresql_fqdn" {
  description = "Private FQDN of the Zone-Redundant PostgreSQL Flexible Server."
  value       = module.postgresql.fqdn
}

output "key_vault_uri" {
  description = "URI of the production Azure Key Vault."
  value       = module.key_vault.vault_uri
}
