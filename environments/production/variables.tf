variable "project" {
  description = "Short lowercase project identifier used for resource naming."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,28}$", var.project))
    error_message = "project must be lowercase alphanumeric with hyphens and start with a letter."
  }
}

variable "environment" {
  description = "Target deployment environment."
  type        = string
  default     = "production"

  validation {
    condition     = var.environment == "production"
    error_message = "This root module is dedicated to the production environment."
  }
}

variable "aws_region" {
  description = "Primary AWS region."
  type        = string
  default     = "ap-southeast-1"
}

variable "owner" {
  description = "Owning team for cost allocation tags."
  type        = string
  default     = "platform"
}

variable "cost_center" {
  description = "Cost center tag."
  type        = string
  default     = "engineering"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDR blocks across Availability Zones."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDR blocks across Availability Zones."
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "Use one shared NAT Gateway (true for cost savings, false for per-AZ HA)."
  type        = bool
  default     = false
}

variable "enable_s3_endpoint" {
  description = "Enable S3 Gateway VPC Endpoint on private subnets."
  type        = bool
  default     = true
}

variable "vpc_interface_endpoints" {
  description = "Optional AWS interface endpoints (e.g., ecr.api, ecr.dkr, secretsmanager, logs)."
  type        = list(string)
  default     = []
}

variable "enable_vpc_flow_logs" {
  description = "Enable VPC Flow Logs streamed to CloudWatch."
  type        = bool
  default     = true
}

variable "alb_ingress_cidrs" {
  description = "CIDR blocks allowed to reach the public ALB."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "alb_certificate_arn" {
  description = "Optional ACM certificate ARN for HTTPS on the ALB."
  type        = string
  default     = null
}

variable "alb_health_check_path" {
  description = "Health check path for the default ALB target group."
  type        = string
  default     = "/health"
}

variable "enable_waf" {
  description = "Attach AWS WAFv2 (managed rules + rate limiting) to the ALB."
  type        = bool
  default     = true
}

variable "waf_rate_limit" {
  description = "Maximum requests per 5-minute window per source IP."
  type        = number
  default     = 2000
}

variable "enable_deletion_protection" {
  description = "Protect stateful resources (ALB, RDS) against accidental deletion."
  type        = bool
  default     = true
}

variable "dns_zone_name" {
  description = "Optional Route 53 public hosted zone name (leave null to disable DNS module)."
  type        = string
  default     = null
}

variable "dns_create_zone" {
  description = "Create a new hosted zone instead of referencing an existing one."
  type        = bool
  default     = false
}

variable "dns_records" {
  description = "Optional Route 53 records; alias targets default to the ALB."
  type = map(object({
    name                   = string
    type                   = string
    ttl                    = optional(number, 300)
    values                 = optional(list(string), [])
    evaluate_target_health = optional(bool, true)
  }))
  default = {}
}

variable "ecr_repositories" {
  description = "ECR repositories keyed by logical service name."
  type = map(object({
    image_tag_mutability = optional(string, "IMMUTABLE")
    scan_on_push         = optional(bool, true)
    force_delete         = optional(bool, false)
    lifecycle_policy = optional(object({
      max_image_count = optional(number, 30)
    }), {})
  }))
  default = {}
}

variable "s3_buckets" {
  description = "Private S3 buckets keyed by logical purpose."
  type = map(object({
    name          = optional(string)
    purpose       = optional(string)
    force_destroy = optional(bool)
  }))
  default = {}
}

variable "secrets" {
  description = "AWS Secrets Manager secret containers (populate values out-of-band)."
  type = map(object({
    description             = optional(string)
    kms_key_id              = optional(string)
    recovery_window_in_days = optional(number, 30)
  }))
  default = {}
}

variable "ecs_enable_execute_command" {
  description = "Enable ECS Exec for debugging (recommended false in production)."
  type        = bool
  default     = false
}

variable "ecs_services" {
  description = "ECS Fargate services keyed by logical name."
  type = map(object({
    image            = string
    cpu              = optional(number, 512)
    memory           = optional(number, 1024)
    container_port   = optional(number, 8080)
    desired_count    = optional(number, 2)
    assign_public_ip = optional(bool, false)
    environment      = optional(map(string), {})
    secret_keys      = optional(map(string), {})
    autoscaling = optional(object({
      enabled             = optional(bool, false)
      min_capacity        = optional(number, 1)
      max_capacity        = optional(number, 4)
      cpu_target_value    = optional(number, 70)
      memory_target_value = optional(number, 80)
    }), {})
    iam_policy_statements = optional(list(object({
      sid       = optional(string)
      effect    = optional(string, "Allow")
      actions   = list(string)
      resources = list(string)
    })), [])
  }))
  default = {}
}

variable "rds_databases" {
  description = "Private Amazon RDS instances keyed by logical name."
  type = map(object({
    engine                          = optional(string, "postgres")
    engine_version                  = optional(string, "16")
    instance_class                  = optional(string, "db.t4g.small")
    allocated_storage               = optional(number, 20)
    max_allocated_storage           = optional(number, 100)
    database_name                   = optional(string)
    username                        = optional(string, "app")
    port                            = optional(number, 5432)
    multi_az                        = optional(bool, false)
    backup_retention_period         = optional(number, 7)
    deletion_protection             = optional(bool, false)
    skip_final_snapshot             = optional(bool, true)
    publicly_accessible             = optional(bool, false)
    storage_encrypted               = optional(bool, true)
    manage_master_user_password     = optional(bool, true)
    performance_insights_enabled    = optional(bool, false)
    parameter_group_name            = optional(string)
    enabled_cloudwatch_logs_exports = optional(list(string), ["postgresql", "upgrade"])
  }))
  default = {}
}

variable "elasticache_enabled" {
  description = "Provision a private encrypted ElastiCache Redis cluster."
  type        = bool
  default     = false
}

variable "elasticache_node_type" {
  description = "ElastiCache Redis node type."
  type        = string
  default     = "cache.t4g.micro"
}

variable "elasticache_num_nodes" {
  description = "Number of ElastiCache Redis nodes (1 for staging, >=2 for production HA)."
  type        = number
  default     = 2
}

variable "sqs_queues" {
  description = "Encrypted SQS queues with optional DLQs keyed by logical name."
  type = map(object({
    fifo_queue                  = optional(bool, false)
    content_based_deduplication = optional(bool, true)
    visibility_timeout_seconds  = optional(number, 60)
    message_retention_seconds   = optional(number, 345600)
    receive_wait_time_seconds   = optional(number, 10)
    enable_dlq                  = optional(bool, true)
    max_receive_count           = optional(number, 5)
    dlq_retention_seconds       = optional(number, 1209600)
  }))
  default = {}
}

variable "static_sites" {
  description = "Static web frontends served via private S3 + CloudFront OAC."
  type = map(object({
    bucket_name              = optional(string)
    aliases                  = optional(list(string), [])
    certificate_arn          = optional(string)
    default_root_object      = optional(string, "index.html")
    error_response_page_path = optional(string, "/index.html")
    price_class              = optional(string, "PriceClass_100")
    enable_ipv6              = optional(bool, true)
    force_destroy            = optional(bool, false)
  }))
  default = {}
}

variable "eks_enabled" {
  description = "Enable optional Amazon EKS cluster provisioning."
  type        = bool
  default     = false
}

variable "eks_cluster_version" {
  description = "Kubernetes version for EKS."
  type        = string
  default     = "1.31"
}

variable "eks_node_groups" {
  description = "Managed EKS node groups."
  type = map(object({
    instance_types = list(string)
    capacity_type  = optional(string, "ON_DEMAND")
    min_size       = number
    max_size       = number
    desired_size   = number
    disk_size      = optional(number, 50)
  }))
  default = {}
}

variable "observability_enabled" {
  description = "Enable AWS-native CloudWatch Alarms, Dashboard, and SNS alerts."
  type        = bool
  default     = true
}

variable "alert_emails" {
  description = "Optional list of email addresses for SNS alert notifications."
  type        = list(string)
  default     = []
}