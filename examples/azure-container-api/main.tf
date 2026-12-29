terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "southeastasia"
}

variable "tenant_id" {
  description = "Microsoft Entra ID tenant UUID."
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

resource "azurerm_resource_group" "example" {
  name     = "example-aca-api-rg"
  location = var.location
}

module "network" {
  source = "../../modules/azure/network"

  name_prefix              = "example-aca"
  location                 = var.location
  resource_group_name      = azurerm_resource_group.example.name
  enable_nat_gateway       = false
  create_private_dns_zones = false
}

module "observability" {
  source = "../../modules/azure/observability"

  name_prefix         = "example-aca"
  location            = var.location
  resource_group_name = azurerm_resource_group.example.name
  retention_in_days   = 30
}

module "key_vault" {
  source = "../../modules/azure/key-vault"

  name                = "exaca01-kv"
  location            = var.location
  resource_group_name = azurerm_resource_group.example.name
  tenant_id           = var.tenant_id
  allowed_subnet_ids  = [module.network.container_apps_subnet_id]
}

module "container_apps" {
  source = "../../modules/azure/container-apps"

  name_prefix                = "example-aca"
  location                   = var.location
  resource_group_name        = azurerm_resource_group.example.name
  infrastructure_subnet_id   = module.network.container_apps_subnet_id
  log_analytics_workspace_id = module.observability.log_analytics_workspace_id
  services = {
    api = {
      image        = "mcr.microsoft.com/k8se/quickstart:1.0.0"
      min_replicas = 1
      max_replicas = 3
      target_port  = 80
    }
  }
}

output "api_fqdn" {
  description = "Public HTTPS FQDN of the example Azure Container App."
  value       = module.container_apps.app_fqdns["api"]
}
