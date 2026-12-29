mock_provider "azurerm" {}

run "rejects_invalid_vnet_cidr" {
  command = plan

  variables {
    name_prefix         = "test-az"
    location            = "southeastasia"
    resource_group_name = "test-az-rg"
    vnet_address_space  = "invalid-cidr"
  }

  expect_failures = [
    var.vnet_address_space,
  ]
}

run "creates_segmented_vnet_nat_and_private_dns_zones" {
  command = plan

  variables {
    name_prefix              = "test-az"
    location                 = "southeastasia"
    resource_group_name      = "test-az-rg"
    enable_nat_gateway       = true
    create_private_dns_zones = true
  }

  assert {
    condition     = azurerm_virtual_network.this.name == "test-az-vnet"
    error_message = "VNet must follow <name_prefix>-vnet naming convention."
  }

  assert {
    condition     = length(azurerm_nat_gateway.this) == 1
    error_message = "NAT Gateway must be provisioned when enable_nat_gateway is true."
  }

  assert {
    condition     = length(azurerm_private_dns_zone.this) == 3
    error_message = "All 3 Private DNS Zones (postgres, key_vault, blob) must be provisioned."
  }
}
