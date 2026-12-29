mock_provider "azurerm" {}

run "rejects_invalid_sku" {
  command = plan

  variables {
    namespace_name      = "sb-tfref-prd01"
    location            = "southeastasia"
    resource_group_name = "test-rg"
    sku                 = "Enterprise"
  }

  expect_failures = [
    var.sku,
  ]
}

run "provisions_tls12_namespace_and_dead_letter_queues" {
  command = plan

  variables {
    namespace_name      = "sb-tfref-prd01"
    location            = "southeastasia"
    resource_group_name = "test-rg"
    sku                 = "Premium"
    queues = {
      "relay-fast" = {
        max_delivery_count = 5
      }
      "pdf-batch" = {
        max_delivery_count = 3
      }
    }
  }

  assert {
    condition     = azurerm_servicebus_namespace.this.minimum_tls_version == "1.2"
    error_message = "Service Bus must enforce TLS 1.2."
  }

  assert {
    condition     = azurerm_servicebus_namespace.this.local_auth_enabled == false
    error_message = "Service Bus must prefer Entra ID RBAC over SAS keys by default."
  }

  assert {
    condition     = azurerm_servicebus_queue.this["pdf-batch"].dead_lettering_on_message_expiration == true
    error_message = "Queues must enable dead-lettering on message expiration by default."
  }
}
