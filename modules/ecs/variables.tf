variable "name_prefix" {
  type        = string
  description = "Prefix for resource names."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID."
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private subnet IDs for ECS services."
}

variable "alb_security_group_id" {
  type        = string
  description = "ALB security group allowed to reach ECS services."
  default     = null
}

variable "default_target_group_arn" {
  type        = string
  description = "Default target group ARN for services that do not specify one."
  default     = null
}

variable "log_retention_days" {
  type        = number
  description = "CloudWatch Logs retention period in days."
  default     = 30
}

variable "enable_execute_command" {
  type        = bool
  description = "Enable ECS Exec for container debugging (recommended false in production)."
  default     = false
}

variable "enable_deployment_circuit_breaker" {
  type        = bool
  description = "Enable ECS deployment circuit breaker with automatic rollback on failed deployments."
  default     = true
}

variable "services" {
  description = "ECS Fargate services keyed by logical service name."
  type = map(object({
    image            = string
    cpu              = optional(number, 256)
    memory           = optional(number, 512)
    container_port   = optional(number, 8080)
    desired_count    = optional(number, 1)
    assign_public_ip = optional(bool, false)
    target_group_arn = optional(string)
    environment      = optional(map(string), {})
    secrets          = optional(map(string), {})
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

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
