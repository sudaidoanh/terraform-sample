variable "name" {
  description = "Globally unique Azure Storage Account name (3-24 lowercase alphanumeric characters)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "Storage account name must be 3-24 lowercase letters and numbers only."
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

variable "account_tier" {
  description = "Storage account tier (Standard or Premium)."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Premium"], var.account_tier)
    error_message = "account_tier must be Standard or Premium."
  }
}

variable "account_replication_type" {
  description = "Replication strategy (LRS, ZRS, GRS, GZRS)."
  type        = string
  default     = "ZRS"

  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "GZRS"], var.account_replication_type)
    error_message = "account_replication_type must be LRS, ZRS, GRS, or GZRS."
  }
}

variable "public_network_access_enabled" {
  description = "Allow public network access to the storage account."
  type        = bool
  default     = false
}

variable "shared_access_key_enabled" {
  description = "Allow shared access key authorization (prefer false with Entra ID / Managed Identity RBAC)."
  type        = bool
  default     = false
}

variable "blob_soft_delete_days" {
  description = "Blob soft-delete retention period in days (1-365)."
  type        = number
  default     = 14

  validation {
    condition     = var.blob_soft_delete_days >= 1 && var.blob_soft_delete_days <= 365
    error_message = "blob_soft_delete_days must be between 1 and 365."
  }
}

variable "container_names" {
  description = "Set of private blob container names to create."
  type        = set(string)
  default     = []
}

variable "allowed_subnet_ids" {
  description = "Subnet IDs allowed through Storage network rules."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to resources."
  type        = map(string)
  default     = {}
}
