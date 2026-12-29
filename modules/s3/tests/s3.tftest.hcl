mock_provider "aws" {}

variables {
  name_prefix         = "floci-demo"
  force_destroy       = false
  enable_versioning   = true
  enable_encryption   = true
  block_public_access = true
}

run "defaults_bucket_name_and_security_controls" {
  command = plan

  variables {
    buckets = {
      uploads = {}
    }
  }

  assert {
    condition     = aws_s3_bucket.this["uploads"].bucket == "floci-demo-uploads"
    error_message = "Bucket name must fall back to <name_prefix>-<key> when optional name is omitted."
  }

  assert {
    condition     = aws_s3_bucket_public_access_block.this["uploads"].block_public_acls == true && aws_s3_bucket_public_access_block.this["uploads"].restrict_public_buckets == true
    error_message = "Public access block must remain enabled when block_public_access is true."
  }

  assert {
    condition     = aws_s3_bucket_versioning.this["uploads"].versioning_configuration[0].status == "Enabled"
    error_message = "Bucket versioning must be enabled when enable_versioning is true."
  }
}

run "respects_explicit_bucket_name" {
  command = plan

  variables {
    buckets = {
      uploads = {
        name = "custom-org-uploads-01"
      }
    }
  }

  assert {
    condition     = aws_s3_bucket.this["uploads"].bucket == "custom-org-uploads-01"
    error_message = "Explicit bucket name must override the generated fallback."
  }
}

run "creates_default_artifacts_bucket_when_map_empty" {
  command = plan

  variables {
    buckets = {}
  }

  assert {
    condition     = aws_s3_bucket.this["artifacts"].bucket == "floci-demo-artifacts"
    error_message = "Empty buckets map must create the default <name_prefix>-artifacts bucket."
  }
}
