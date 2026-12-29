output "primary_endpoint_address" {
  value       = aws_elasticache_replication_group.this.primary_endpoint_address
  description = "Primary Redis endpoint address."
}

output "reader_endpoint_address" {
  value       = aws_elasticache_replication_group.this.reader_endpoint_address
  description = "Reader Redis endpoint address."
}

output "security_group_id" {
  value       = aws_security_group.this.id
  description = "ElastiCache security group ID."
}
