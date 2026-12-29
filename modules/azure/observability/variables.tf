variable "name_prefix" {
  description = "Naming prefix for Azure observability resources."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Azure Resource Group name."
  type        = string
}

variable "retention_in_days" {
  description = "Log Analytics workspace retention in days (30-730)."
  type        = number
  default     = 30

  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 730
    error_message = "retention_in_days must be between 30 and 730."
  }
}

variable "alert_email" {
  description = "Optional operations email address notified by the Azure Monitor Action Group."
  type        = string
  default     = null
}

variable "enable_postgresql_alerts" {
  description = "Create a high-CPU alert rule for PostgreSQL Flexible Server."
  type        = bool
  default     = false
}

variable "postgresql_server_id" {
  description = "PostgreSQL Flexible Server resource ID (required when enable_postgresql_alerts is true)."
  type        = string
  default     = null
}

variable "enable_servicebus_dlq_alerts" {
  description = "Create a Dead-Lettered messages alert rule for Service Bus Namespace."
  type        = bool
  default     = false
}

variable "servicebus_namespace_id" {
  description = "Service Bus Namespace resource ID (required when enable_servicebus_dlq_alerts is true)."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to resources."
  type        = map(string)
  default     = {}
}
