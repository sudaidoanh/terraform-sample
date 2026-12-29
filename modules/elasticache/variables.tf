variable "name_prefix" {
  type        = string
  description = "Prefix for ElastiCache resource names."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID."
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private subnet IDs for the ElastiCache subnet group."
}

variable "allowed_security_group_ids" {
  type        = list(string)
  description = "Security group IDs authorized to connect to Redis."
  default     = []
}

variable "engine_version" {
  type        = string
  description = "Redis engine version."
  default     = "7.1"
}

variable "node_type" {
  type        = string
  description = "ElastiCache node type."
  default     = "cache.t4g.micro"
}

variable "port" {
  type        = number
  description = "Redis port."
  default     = 6379
}

variable "num_cache_clusters" {
  type        = number
  description = "Number of cache nodes (1 for single node, >= 2 for HA failover)."
  default     = 1

  validation {
    condition     = var.num_cache_clusters >= 1 && var.num_cache_clusters <= 6
    error_message = "num_cache_clusters must be between 1 and 6."
  }
}

variable "automatic_failover_enabled" {
  type        = bool
  description = "Enable automatic failover when num_cache_clusters > 1."
  default     = true
}

variable "multi_az_enabled" {
  type        = bool
  description = "Enable Multi-AZ placement when num_cache_clusters > 1."
  default     = true
}

variable "snapshot_retention_limit" {
  type        = number
  description = "Number of days to retain automated snapshots."
  default     = 7
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
