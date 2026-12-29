variable "name" {
  description = "Globally unique Azure Container Registry name (5-50 alphanumeric characters)."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.name))
    error_message = "ACR name must be 5-50 alphanumeric characters only."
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
  description = "ACR SKU (Basic, Standard, or Premium)."
  type        = string
  default     = "Premium"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "sku must be Basic, Standard, or Premium."
  }
}

variable "zone_redundancy_enabled" {
  description = "Enable zone redundancy (Premium SKU only)."
  type        = bool
  default     = false
}

variable "public_network_access_enabled" {
  description = "Allow public network access to the registry."
  type        = bool
  default     = false
}

variable "retention_policy_in_days" {
  description = "Retention period in days for untagged manifests (Premium SKU only)."
  type        = number
  default     = 14

  validation {
    condition     = var.retention_policy_in_days >= 1 && var.retention_policy_in_days <= 365
    error_message = "retention_policy_in_days must be between 1 and 365."
  }
}

variable "pull_principal_ids" {
  description = "Map of logical labels to Entra principal IDs granted the AcrPull role."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags applied to resources."
  type        = map(string)
  default     = {}
}
