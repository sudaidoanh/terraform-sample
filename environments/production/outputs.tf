output "vpc_id" {
  description = "Provisioned VPC ID."
  value       = module.network.vpc_id
}

output "alb_dns_name" {
  description = "Public Application Load Balancer DNS name."
  value       = module.alb.dns_name
}

output "ecr_repository_urls" {
  description = "ECR repository URLs keyed by logical service."
  value       = module.ecr.repository_urls
}

output "ecs_cluster_name" {
  description = "ECS Fargate cluster name."
  value       = module.ecs.cluster_name
}

output "rds_endpoints" {
  description = "Private RDS endpoints."
  value       = try(module.rds[0].endpoints, {})
}

output "static_site_domains" {
  description = "CloudFront distribution domains for static frontends."
  value       = try(module.static_site[0].distribution_domain_names, {})
}

output "secret_arns" {
  description = "AWS Secrets Manager ARNs (values populated out-of-band)."
  value       = module.secrets.secret_arns
}

output "eks_cluster_endpoint" {
  description = "Optional EKS API server endpoint."
  value       = try(module.eks[0].cluster_endpoint, null)
}