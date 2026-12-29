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
  description = "Private subnet IDs for database subnet group."
}

variable "allowed_security_group_ids" {
  type        = list(string)
  description = "Security groups allowed to reach the database."
  default     = []
}

variable "databases" {
  description = "RDS instances keyed by logical database name."
  type = map(object({
    engine                          = optional(string, "postgres")
    engine_version                  = optional(string, "16")
    instance_class                  = optional(string, "db.t4g.micro")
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
    performance_insights_enabled    = optional(bool, true)
    manage_master_user_password     = optional(bool, true)
    parameter_group_name            = optional(string)
    enabled_cloudwatch_logs_exports = optional(list(string), [])
  }))
  default = {}
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
