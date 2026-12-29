mock_provider "aws" {}

run "defaults_repository_name_when_omitted" {
  command = plan

  variables {
    name_prefix = "floci-demo"
    repositories = {
      api = {}
    }
  }

  assert {
    condition     = aws_ecr_repository.this["api"].name == "floci-demo/api"
    error_message = "Repository name must fall back to <name_prefix>/<key> when optional name is omitted."
  }

  assert {
    condition     = aws_ecr_repository.this["api"].image_tag_mutability == "IMMUTABLE"
    error_message = "ECR repositories must default to IMMUTABLE tags."
  }

  assert {
    condition     = aws_ecr_repository.this["api"].image_scanning_configuration[0].scan_on_push == true
    error_message = "ECR repositories must enable scan_on_push by default."
  }
}

run "respects_explicit_repository_name" {
  command = plan

  variables {
    name_prefix = "floci-demo"
    repositories = {
      api = {
        name = "custom/api-service"
      }
    }
  }

  assert {
    condition     = aws_ecr_repository.this["api"].name == "custom/api-service"
    error_message = "Explicit repository name must override the generated fallback."
  }
}
