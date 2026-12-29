mock_provider "azurerm" {}

run "rejects_invalid_storage_account_name" {
  command = plan

  variables {
    name                = "Invalid-Name-With-Hyphens"
    location            = "southeastasia"
    resource_group_name = "test-rg"
  }

  expect_failures = [
    var.name,
  ]
}

run "enforces_https_tls12_and_private_containers" {
  command = plan

  variables {
    name                = "tfrefprd01st"
    location            = "southeastasia"
    resource_group_name = "test-rg"
    container_names     = toset(["documents"])
  }

  assert {
    condition     = azurerm_storage_account.this.https_traffic_only_enabled == true
    error_message = "Storage account must require HTTPS traffic."
  }

  assert {
    condition     = azurerm_storage_account.this.min_tls_version == "TLS1_2"
    error_message = "Storage account must enforce TLS 1.2."
  }

  assert {
    condition     = azurerm_storage_account.this.allow_nested_items_to_be_public == false
    error_message = "Public blob access must be disabled."
  }

  assert {
    condition     = azurerm_storage_container.this["documents"].container_access_type == "private"
    error_message = "All storage containers must remain private."
  }
}
