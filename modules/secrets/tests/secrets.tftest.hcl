mock_provider "aws" {}

run "rejects_invalid_recovery_window" {
  command = plan

  variables {
    name_prefix = "test-prod"
    secrets = {
      "api/key" = {
        recovery_window_in_days = 3
      }
    }
  }

  expect_failures = [
    var.secrets,
  ]
}

run "creates_secret_container_without_plaintext_value" {
  command = plan

  variables {
    name_prefix = "test-prod"
    secrets = {
      "api/key" = {
        description             = "API key managed out-of-band"
        recovery_window_in_days = 30
      }
    }
  }

  assert {
    condition     = aws_secretsmanager_secret.this["api/key"].name == "test-prod/api/key"
    error_message = "Secret name must follow <name_prefix>/<key> convention."
  }
}
