output "repository_names" {
  value       = { for key, repo in aws_ecr_repository.this : key => repo.name }
  description = "ECR repository names."
}

output "repository_urls" {
  value       = { for key, repo in aws_ecr_repository.this : key => repo.repository_url }
  description = "ECR repository URLs."
}

output "repository_arns" {
  value       = { for key, repo in aws_ecr_repository.this : key => repo.arn }
  description = "ECR repository ARNs."
}
