# Remote State & State Locking

Production Terraform state must never live on developer workstations. Each environment root configures an empty `backend "s3" {}` (AWS) or `backend "azurerm" {}` (Azure) block initialized via a local gitignored `backend.hcl` (or CI `-backend-config` flags).

---

## 1. Bootstrap State Resources (macOS / Linux / Git Bash)

### AWS (S3 + DynamoDB Locking)

```bash
./scripts/bootstrap-aws-backend.sh \
  --bucket your-org-terraform-state \
  --table your-org-terraform-locks \
  --region ap-southeast-1
```

Creates:
- An encrypted (AES-256), versioned, private S3 bucket with Public Access Block enabled.
- A `PAY_PER_REQUEST` DynamoDB table (`LockID`) for concurrent state locking.

### Azure (Blob Storage + Entra ID Auth)

```bash
./scripts/bootstrap-azure-backend.sh \
  --resource-group your-org-tfstate-rg \
  --storage-account yourorgtfstatest01 \
  --location southeastasia
```

Creates:
- A hardened `Standard_ZRS` Storage Account (`https-only`, TLS 1.2, blob versioning, 14-day soft-delete, shared key & public blob access disabled).
- A private `tfstate` blob container accessed via Microsoft Entra ID (`use_azuread_auth = true`) with native blob lease locking.

---

## 2. Initialize an Environment

Copy `backend.hcl.example` to `backend.hcl` inside the target environment directory (`environments/staging/`, `environments/production/`, `environments/azure-staging/`, or `environments/azure-production/`), fill in your backend values, and run:

```bash
terraform init -backend-config=backend.hcl
```

`backend.hcl` is gitignored by default so account-specific state bucket/storage names stay out of version control.
