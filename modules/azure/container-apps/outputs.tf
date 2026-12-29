output "environment_id" {
  description = "Resource ID of the Azure Container Apps Environment."
  value       = azurerm_container_app_environment.this.id
}

output "managed_identity_id" {
  description = "Resource ID of the User-Assigned Managed Identity."
  value       = azurerm_user_assigned_identity.this.id
}

output "managed_identity_principal_id" {
  description = "Principal ID of the User-Assigned Managed Identity (for AcrPull & Key Vault RBAC)."
  value       = azurerm_user_assigned_identity.this.principal_id
}

output "app_fqdns" {
  description = "Map of Container App HTTPS FQDNs."
  value       = { for k, app in azurerm_container_app.this : k => app.ingress[0].fqdn }
}
