output "secret_arns" {
  value       = { for key, secret in aws_secretsmanager_secret.this : key => secret.arn }
  description = "Secret ARNs by logical key."
}

output "secret_names" {
  value       = { for key, secret in aws_secretsmanager_secret.this : key => secret.name }
  description = "Secret names by logical key."
}
