output "database_identifiers" {
  value       = { for key, db in aws_db_instance.this : key => db.identifier }
  description = "RDS instance identifiers by logical key."
}

output "database_endpoints" {
  value       = { for key, db in aws_db_instance.this : key => db.endpoint }
  description = "Database endpoints by logical key."
}

output "database_ports" {
  value       = { for key, db in aws_db_instance.this : key => db.port }
  description = "Database ports by logical key."
}

output "database_names" {
  value       = { for key, db in aws_db_instance.this : key => db.db_name }
  description = "Database names by logical key."
}

output "master_user_secret_arns" {
  value       = { for key, db in aws_db_instance.this : key => try(db.master_user_secret[0].secret_arn, null) }
  description = "AWS-managed master user secret ARNs by logical key."
}

output "security_group_id" {
  value       = aws_security_group.database.id
  description = "Database security group ID."
}
