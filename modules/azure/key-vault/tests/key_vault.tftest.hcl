mock_provider "azurerm" {}

run "rejects_invalid_soft_delete_retention" {
  command = plan

  variables {
    name                       = "testprod01-kv"
    location                   = "southeastasia"
    resource_group_name        = "test-rg"
    tenant_id                  = "00000000-0000-0000-0000-000000000000"
    soft_delete_retention_days = 3
  }

  expect_failures = [
    var.soft_delete_retention_days,
  ]
}

run "enforces_rbac_purge_protection_and_deny_acls" {
  command = plan

  variables {
    name                = "testprod01-kv"
    location            = "southeastasia"
    resource_group_name = "test-rg"
    tenant_id           = "00000000-0000-0000-0000-000000000000"
  }

  assert {
    condition     = azurerm_key_vault.this.rbac_authorization_enabled == true
    error_message = "Key Vault must enforce Azure RBAC authorization."
  }

  assert {
    condition     = azurerm_key_vault.this.purge_protection_enabled == true
    error_message = "Key Vault must enable purge protection by default."
  }

  assert {
    condition     = azurerm_key_vault.this.public_network_access_enabled == false
    error_message = "Key Vault public network access must be disabled by default."
  }
}
