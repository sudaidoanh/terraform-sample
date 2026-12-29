variable "namespace_name" {
  description = "Globally unique Azure Service Bus Namespace name (6-50 alphanumeric or hyphen characters)."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{4,48}[a-zA-Z0-9]$", var.namespace_name)) && !endswith(lower(var.namespace_name), "-sb") && !endswith(lower(var.namespace_name), "-mgmt")
    error_message = "namespace_name must be 6-50 alphanumeric/hyphen characters and cannot end with -sb or -mgmt."
  }
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Azure Resource Group name."
  type        = string
}

variable "sku" {
  description = "Service Bus SKU (Basic, Standard, or Premium)."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "sku must be Basic, Standard, or Premium."
  }
}

variable "capacity" {
  description = "Messaging units for Premium SKU (1, 2, 4, 8, or 16)."
  type        = number
  default     = 1

  validation {
    condition     = contains([1, 2, 4, 8, 16], var.capacity)
    error_message = "capacity must be 1, 2, 4, 8, or 16."
  }
}

variable "local_auth_enabled" {
  description = "Allow SAS key auth (prefer false to enforce Microsoft Entra ID RBAC)."
  type        = bool
  default     = false
}

variable "public_network_access_enabled" {
  description = "Allow public network access to the Service Bus namespace."
  type        = bool
  default     = false
}

variable "queues" {
  description = "Map of Service Bus queues to provision (each with built-in dead-letter subqueue)."
  type = map(object({
    max_delivery_count                   = optional(number, 5)
    lock_duration                        = optional(string, "PT1M")
    default_message_ttl                  = optional(string, "P7D")
    dead_lettering_on_message_expiration = optional(bool, true)
    requires_duplicate_detection         = optional(bool, false)
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to resources."
  type        = map(string)
  default     = {}
}
