output "vpc_id" {
  description = "Provisioned VPC ID."
  value       = module.network.vpc_id
}

output "alb_dns_name" {
  description = "Public Application Load Balancer DNS name."
  value       = module.alb.dns_name
}

output "waf_web_acl_arn" {
  description = "Optional AWS WAFv2 Web ACL ARN."
  value       = try(module.waf[0].web_acl_arn, null)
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
  value       = try(module.rds[0].database_endpoints, {})
}

output "redis_primary_endpoint" {
  description = "Private ElastiCache Redis primary endpoint."
  value       = try(module.elasticache[0].primary_endpoint_address, null)
}

output "sqs_queue_urls" {
  description = "Provisioned SQS queue URLs."
  value       = try(module.sqs[0].queue_urls, {})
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

output "alerts_sns_topic_arn" {
  description = "CloudWatch Alerts SNS Topic ARN."
  value       = try(module.observability[0].sns_topic_arn, null)
}