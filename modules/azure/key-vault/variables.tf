variable "name" {
  description = "Globally unique Azure Key Vault name (3-24 alphanumeric or hyphen characters)."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$", var.name))
    error_message = "Key Vault name must be 3-24 characters, start with a letter, and contain only alphanumerics or hyphens."
  }
}

variable "location" {
  description = "Azure region for the Key Vault."
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group name."
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra ID tenant UUID."
  type        = string
}

variable "sku_name" {
  description = "Key Vault SKU (standard or premium)."
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["standard", "premium"], var.sku_name)
    error_message = "sku_name must be standard or premium."
  }
}

variable "soft_delete_retention_days" {
  description = "Soft-delete retention window in days (7-90)."
  type        = number
  default     = 90

  validation {
    condition     = var.soft_delete_retention_days >= 7 && var.soft_delete_retention_days <= 90
    error_message = "soft_delete_retention_days must be between 7 and 90."
  }
}

variable "purge_protection_enabled" {
  description = "Enable purge protection to prevent permanent deletion before soft-delete retention expires."
  type        = bool
  default     = true
}

variable "public_network_access_enabled" {
  description = "Whether public network access is enabled for the Key Vault."
  type        = bool
  default     = false
}

variable "allowed_subnet_ids" {
  description = "Virtual network subnet IDs allowed through Key Vault network ACLs."
  type        = list(string)
  default     = []
}

variable "allowed_ip_rules" {
  description = "Optional CIDR blocks allowed through Key Vault network ACLs."
  type        = list(string)
  default     = []
}

variable "secret_reader_principal_ids" {
  description = "Map of logical labels to Entra principal IDs granted 'Key Vault Secrets User' via Azure RBAC."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags applied to resources."
  type        = map(string)
  default     = {}
}
