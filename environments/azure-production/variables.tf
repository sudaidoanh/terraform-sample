variable "project" {
  description = "Short project identifier used for resource naming and tags."
  type        = string
  default     = "tfref"
}

variable "environment" {
  description = "Deployment environment name."
  type        = string
  default     = "production"
}

variable "location" {
  description = "Azure region supporting Availability Zones."
  type        = string
  default     = "southeastasia"
}

variable "owner" {
  description = "Owning team or individual."
  type        = string
  default     = "platform-team"
}

variable "tenant_id" {
  description = "Microsoft Entra ID tenant UUID."
  type        = string
}

variable "name_suffix" {
  description = "Short unique lowercase alphanumeric suffix for globally unique Azure names."
  type        = string
  default     = "prd01"

  validation {
    condition     = can(regex("^[a-z0-9]{3,8}$", var.name_suffix))
    error_message = "name_suffix must be 3-8 lowercase alphanumeric characters."
  }
}

variable "postgresql_admin_password" {
  description = "PostgreSQL Flexible Server administrator password (supply via TF_VAR_postgresql_admin_password)."
  type        = string
  sensitive   = true
}

variable "api_image" {
  description = "Pinned immutable container image for the production API."
  type        = string
  default     = "mcr.microsoft.com/k8se/quickstart:1.0.0"

  validation {
    condition     = !endswith(var.api_image, ":latest")
    error_message = "Production images must use an immutable version tag, never :latest."
  }
}

variable "api_min_replicas" {
  description = "Minimum replica count for production high availability (must be >= 2)."
  type        = number
  default     = 2

  validation {
    condition     = var.api_min_replicas >= 2
    error_message = "Production services must run at least 2 replicas for high availability."
  }
}

variable "alert_email" {
  description = "Operations alert email address."
  type        = string
  default     = "ops@example.com"
}
