output "redis_id" {
  description = "Resource ID of the Azure Cache for Redis."
  value       = azurerm_redis_cache.this.id
}

output "hostname" {
  description = "Hostname of the Redis cache."
  value       = azurerm_redis_cache.this.hostname
}

output "ssl_port" {
  description = "TLS port for Redis connections."
  value       = azurerm_redis_cache.this.ssl_port
}
