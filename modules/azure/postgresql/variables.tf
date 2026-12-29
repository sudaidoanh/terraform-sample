variable "name" {
  description = "Globally unique Azure PostgreSQL Flexible Server name."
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

variable "delegated_subnet_id" {
  description = "Delegated VNet subnet ID for private PostgreSQL Flexible Server access."
  type        = string
}

variable "private_dns_zone_id" {
  description = "Private DNS Zone ID (privatelink.postgres.database.azure.com)."
  type        = string
}

variable "postgresql_version" {
  description = "Major PostgreSQL engine version."
  type        = string
  default     = "16"

  validation {
    condition     = contains(["14", "15", "16"], var.postgresql_version)
    error_message = "postgresql_version must be 14, 15, or 16."
  }
}

variable "sku_name" {
  description = "PostgreSQL Flexible Server compute SKU (e.g. B_Standard_B1ms or GP_Standard_D2s_v3)."
  type        = string
  default     = "B_Standard_B1ms"
}

variable "storage_mb" {
  description = "Allocated storage in MB (minimum 32768)."
  type        = number
  default     = 32768

  validation {
    condition     = var.storage_mb >= 32768
    error_message = "storage_mb must be at least 32768 (32 GB)."
  }
}

variable "backup_retention_days" {
  description = "Point-in-time backup retention in days (7-35)."
  type        = number
  default     = 14

  validation {
    condition     = var.backup_retention_days >= 7 && var.backup_retention_days <= 35
    error_message = "backup_retention_days must be between 7 and 35."
  }
}

variable "geo_redundant_backup_enabled" {
  description = "Enable geo-redundant backups for disaster recovery."
  type        = bool
  default     = false
}

variable "high_availability_mode" {
  description = "High availability mode (Disabled, SameZone, or ZoneRedundant)."
  type        = string
  default     = "Disabled"

  validation {
    condition     = contains(["Disabled", "SameZone", "ZoneRedundant"], var.high_availability_mode)
    error_message = "high_availability_mode must be Disabled, SameZone, or ZoneRedundant."
  }
}

variable "zone" {
  description = "Primary availability zone."
  type        = string
  default     = "1"
}

variable "standby_availability_zone" {
  description = "Standby availability zone when high_availability_mode is ZoneRedundant."
  type        = string
  default     = "2"
}

variable "administrator_login" {
  description = "Administrator username."
  type        = string
  default     = "pgadmin"
}

variable "administrator_password" {
  description = "Administrator password supplied via secure CI variable or Key Vault (never committed)."
  type        = string
  sensitive   = true
}

variable "databases" {
  description = "Set of application database names to create on the server."
  type        = set(string)
  default     = ["app"]
}

variable "tags" {
  description = "Tags applied to resources."
  type        = map(string)
  default     = {}
}
