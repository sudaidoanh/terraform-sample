variable "name_prefix" {
  description = "Naming prefix applied to Azure networking resources."
  type        = string
}

variable "location" {
  description = "Azure region where networking resources are deployed."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Azure Resource Group."
  type        = string
}

variable "vnet_address_space" {
  description = "CIDR block for the Azure Virtual Network."
  type        = string
  default     = "10.20.0.0/16"

  validation {
    condition     = can(cidrhost(var.vnet_address_space, 0))
    error_message = "vnet_address_space must be a valid IPv4 CIDR block."
  }
}

variable "container_apps_subnet_cidr" {
  description = "CIDR block delegated to Azure Container Apps Environment (minimum /23 recommended)."
  type        = string
  default     = "10.20.0.0/23"

  validation {
    condition     = can(cidrhost(var.container_apps_subnet_cidr, 0))
    error_message = "container_apps_subnet_cidr must be a valid IPv4 CIDR block."
  }
}

variable "database_subnet_cidr" {
  description = "CIDR block delegated to Azure Database for PostgreSQL Flexible Server."
  type        = string
  default     = "10.20.4.0/24"

  validation {
    condition     = can(cidrhost(var.database_subnet_cidr, 0))
    error_message = "database_subnet_cidr must be a valid IPv4 CIDR block."
  }
}

variable "private_endpoints_subnet_cidr" {
  description = "CIDR block reserved for Azure Private Endpoints (Key Vault, Storage, Redis, Service Bus)."
  type        = string
  default     = "10.20.8.0/24"

  validation {
    condition     = can(cidrhost(var.private_endpoints_subnet_cidr, 0))
    error_message = "private_endpoints_subnet_cidr must be a valid IPv4 CIDR block."
  }
}

variable "enable_nat_gateway" {
  description = "Provision an Azure NAT Gateway for deterministic outbound egress from application subnets."
  type        = bool
  default     = true
}

variable "create_private_dns_zones" {
  description = "Create Private DNS Zones linked to the VNet for PostgreSQL, Key Vault, and Blob Storage."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to all resources created by this module."
  type        = map(string)
  default     = {}
}
