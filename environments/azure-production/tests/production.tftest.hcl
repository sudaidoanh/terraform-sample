mock_provider "azurerm" {}

run "rejects_latest_tag_in_production" {
  command = plan

  variables {
    tenant_id                 = "00000000-0000-0000-0000-000000000000"
    postgresql_admin_password = "MockOnly-NotRealPassword!99"
    api_image                 = "mcr.microsoft.com/k8se/quickstart:latest"
  }

  expect_failures = [
    var.api_image,
  ]
}

run "rejects_single_replica_in_production" {
  command = plan

  variables {
    tenant_id                 = "00000000-0000-0000-0000-000000000000"
    postgresql_admin_password = "MockOnly-NotRealPassword!99"
    api_min_replicas          = 1
  }

  expect_failures = [
    var.api_min_replicas,
  ]
}

run "plans_hardened_azure_production_stack" {
  command = plan

  variables {
    tenant_id                 = "00000000-0000-0000-0000-000000000000"
    postgresql_admin_password = "MockOnly-NotRealPassword!99"
    api_image                 = "mcr.microsoft.com/k8se/quickstart:1.0.0"
    api_min_replicas          = 2
  }

  assert {
    condition     = azurerm_resource_group.this.name == "tfref-production-rg"
    error_message = "Production Resource Group name must match <project>-production-rg."
  }
}
