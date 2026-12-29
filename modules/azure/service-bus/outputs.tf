output "namespace_id" {
  description = "Resource ID of the Azure Service Bus namespace."
  value       = azurerm_servicebus_namespace.this.id
}

output "namespace_name" {
  description = "Name of the Azure Service Bus namespace."
  value       = azurerm_servicebus_namespace.this.name
}

output "queue_ids" {
  description = "Map of Service Bus queue IDs."
  value       = { for k, q in azurerm_servicebus_queue.this : k => q.id }
}
