locals {
  name_prefix = "${var.project}-${var.environment}"
  tags = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = var.owner
  }
}

resource "azurerm_resource_group" "this" {
  name     = "${local.name_prefix}-rg"
  location = var.location
  tags     = local.tags
}

module "network" {
  source = "../../modules/azure/network"

  name_prefix                   = local.name_prefix
  location                      = var.location
  resource_group_name           = azurerm_resource_group.this.name
  vnet_address_space            = "10.30.0.0/16"
  container_apps_subnet_cidr    = "10.30.0.0/23"
  database_subnet_cidr          = "10.30.4.0/24"
  private_endpoints_subnet_cidr = "10.30.8.0/24"
  enable_nat_gateway            = true
  create_private_dns_zones      = true
  tags                          = local.tags
}

module "acr" {
  source = "../../modules/azure/container-registry"

  name                          = "${var.project}${var.name_suffix}acr"
  location                      = var.location
  resource_group_name           = azurerm_resource_group.this.name
  sku                           = "Premium"
  zone_redundancy_enabled       = true
  public_network_access_enabled = false
  retention_policy_in_days      = 30
  tags                          = local.tags
}

module "key_vault" {
  source = "../../modules/azure/key-vault"

  name                          = "${var.project}-${var.name_suffix}-kv"
  location                      = var.location
  resource_group_name           = azurerm_resource_group.this.name
  tenant_id                     = var.tenant_id
  sku_name                      = "premium"
  soft_delete_retention_days    = 90
  purge_protection_enabled      = true
  public_network_access_enabled = false
  allowed_subnet_ids            = [module.network.container_apps_subnet_id]
  tags                          = local.tags
}

module "storage" {
  source = "../../modules/azure/storage"

  name                          = "${var.project}${var.name_suffix}st"
  location                      = var.location
  resource_group_name           = azurerm_resource_group.this.name
  account_replication_type      = "ZRS"
  public_network_access_enabled = false
  shared_access_key_enabled     = false
  blob_soft_delete_days         = 30
  container_names               = toset(["documents", "audit-exports"])
  allowed_subnet_ids            = [module.network.container_apps_subnet_id]
  tags                          = local.tags
}

module "postgresql" {
  source = "../../modules/azure/postgresql"

  name                         = "${local.name_prefix}-${var.name_suffix}-pg"
  location                     = var.location
  resource_group_name          = azurerm_resource_group.this.name
  delegated_subnet_id          = module.network.database_subnet_id
  private_dns_zone_id          = module.network.private_dns_zone_ids["postgres"]
  sku_name                     = "GP_Standard_D2s_v3"
  storage_mb                   = 65536
  backup_retention_days        = 30
  geo_redundant_backup_enabled = true
  high_availability_mode       = "ZoneRedundant"
  zone                         = "1"
  standby_availability_zone    = "2"
  administrator_password       = var.postgresql_admin_password
  databases                    = toset(["app", "audit"])
  tags                         = local.tags
}

module "redis" {
  source = "../../modules/azure/redis"

  name                          = "${local.name_prefix}-${var.name_suffix}-redis"
  location                      = var.location
  resource_group_name           = azurerm_resource_group.this.name
  sku_name                      = "Premium"
  family                        = "P"
  capacity                      = 1
  public_network_access_enabled = false
  tags                          = local.tags
}

module "service_bus" {
  source = "../../modules/azure/service-bus"

  namespace_name                = "sb-${local.name_prefix}-${var.name_suffix}"
  location                      = var.location
  resource_group_name           = azurerm_resource_group.this.name
  sku                           = "Premium"
  capacity                      = 1
  local_auth_enabled            = false
  public_network_access_enabled = false
  queues = {
    "relay-fast" = {
      max_delivery_count           = 5
      lock_duration                = "PT1M"
      requires_duplicate_detection = true
    }
    "pdf-batch" = {
      max_delivery_count           = 3
      lock_duration                = "PT5M"
      requires_duplicate_detection = true
    }
  }
  tags = local.tags
}

module "observability" {
  source = "../../modules/azure/observability"

  name_prefix                  = local.name_prefix
  location                     = var.location
  resource_group_name          = azurerm_resource_group.this.name
  retention_in_days            = 90
  alert_email                  = var.alert_email
  enable_postgresql_alerts     = true
  postgresql_server_id         = module.postgresql.server_id
  enable_servicebus_dlq_alerts = true
  servicebus_namespace_id      = module.service_bus.namespace_id
  tags                         = local.tags
}

module "container_apps" {
  source = "../../modules/azure/container-apps"

  name_prefix                = local.name_prefix
  location                   = var.location
  resource_group_name        = azurerm_resource_group.this.name
  infrastructure_subnet_id   = module.network.container_apps_subnet_id
  log_analytics_workspace_id = module.observability.log_analytics_workspace_id
  acr_login_server           = module.acr.login_server
  zone_redundancy_enabled    = true
  services = {
    api = {
      image        = var.api_image
      cpu          = 1.0
      memory       = "2Gi"
      min_replicas = var.api_min_replicas
      max_replicas = 10
      target_port  = 8000
      env_vars = {
        APP_ENV = var.environment
      }
    }
  }
  tags = local.tags
}

resource "azurerm_role_assignment" "aca_acr_pull" {
  scope                = module.acr.registry_id
  role_definition_name = "AcrPull"
  principal_id         = module.container_apps.managed_identity_principal_id
}

resource "azurerm_role_assignment" "aca_kv_secrets_user" {
  scope                = module.key_vault.key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.container_apps.managed_identity_principal_id
}
