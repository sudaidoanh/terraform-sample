variable "name_prefix" {
  type        = string
  description = "Prefix for CloudWatch and SNS resources."
}

variable "alert_emails" {
  type        = list(string)
  description = "Optional list of email addresses subscribed to the SNS alerts topic."
  default     = []
}

variable "enable_alb_alarms" {
  type        = bool
  description = "Enable ALB 5XX and UnHealthyHostCount alarms and dashboard widgets."
  default     = false
}

variable "alb_arn_suffix" {
  type        = string
  description = "ALB ARN suffix for ALB alarms and dashboard widgets."
  default     = null
}

variable "target_group_arn_suffix" {
  type        = string
  description = "ALB target group ARN suffix for unhealthy target alarms."
  default     = null
}

variable "alb_5xx_threshold" {
  type        = number
  description = "5XX error count per minute that triggers an alert."
  default     = 5
}

variable "ecs_cluster_name" {
  type        = string
  description = "ECS cluster name for service alarms."
  default     = null
}

variable "ecs_services" {
  type        = map(string)
  description = "Map of static logical keys to ECS service names to monitor for high CPU."
  default     = {}
}

variable "ecs_cpu_threshold" {
  type        = number
  description = "ECS CPU utilization percentage threshold."
  default     = 80
}

variable "rds_instances" {
  type        = map(string)
  description = "Map of static logical keys to RDS instance identifiers to monitor for high CPU."
  default     = {}
}

variable "rds_cpu_threshold" {
  type        = number
  description = "RDS CPU utilization percentage threshold."
  default     = 80
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
