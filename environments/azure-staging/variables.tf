variable "project" {
  description = "Short project identifier used for resource naming and tags."
  type        = string
  default     = "tfref"
}

variable "environment" {
  description = "Deployment environment name."
  type        = string
  default     = "staging"
}

variable "location" {
  description = "Azure region."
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
  description = "Short unique lowercase alphanumeric suffix for globally unique Azure names (ACR, Key Vault, Storage, Service Bus)."
  type        = string
  default     = "stg01"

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
  description = "Pinned container image for the API Container App (never :latest)."
  type        = string
  default     = "mcr.microsoft.com/k8se/quickstart:1.0.0"
}

variable "alert_email" {
  description = "Optional operations alert email address."
  type        = string
  default     = null
}
