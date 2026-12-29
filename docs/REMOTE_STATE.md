# Remote State & State Locking

Production Terraform state must never live on developer workstations. Each environment root configures an empty `backend "s3" {}` block that is initialized via a local ignored `backend.hcl` (or CI `-backend-config` flags).

## 1. Bootstrap State Resources

Run the included helper script once per AWS account:

```powershell
.\scripts\bootstrap-backend.ps1 `
  -BucketName "your-org-terraform-state" `
  -DynamoTableName "your-org-terraform-locks" `
  -Region "ap-southeast-1"
```

This creates:
- An encrypted, versioned, private S3 bucket with Public Access Block enabled.
- A `PAY_PER_REQUEST` DynamoDB table (`LockID`) for concurrent state locking.

## 2. Initialize an Environment

Copy `backend.hcl.example` to `backend.hcl` inside `environments/staging/` or `environments/production/`, fill in your bucket and lock table names, and run:

```bash
terraform init -backend-config=backend.hcl
```

`backend.hcl` is gitignored by default so account-specific state bucket names stay out of version control.
