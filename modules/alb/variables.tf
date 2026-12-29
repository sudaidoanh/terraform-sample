variable "name_prefix" {
  type        = string
  description = "Prefix for ALB resource names."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID."
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "Public subnet IDs for the ALB."
}

variable "security_group_ids" {
  type        = list(string)
  description = "Security group IDs attached to the ALB."
}

variable "target_port" {
  type        = number
  description = "Default port for target group traffic."
  default     = 8080
}

variable "certificate_arn" {
  type        = string
  description = "Optional ACM certificate ARN for HTTPS listener (redirects HTTP -> HTTPS when set)."
  default     = null
}

variable "health_check_path" {
  type        = string
  description = "Health check path for default target group."
  default     = "/health"
}

variable "enable_deletion_protection" {
  type        = bool
  description = "Enable ALB deletion protection."
  default     = false
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
