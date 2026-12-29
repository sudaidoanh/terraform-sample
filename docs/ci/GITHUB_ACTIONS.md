# GitHub Actions CI/CD (OIDC)

This repository includes three workflows under `.github/workflows/`:

| Workflow | Trigger | Purpose |
| :--- | :--- | :--- |
| `terraform-ci.yml` | Push to `main`, PRs | Runs `terraform fmt -check`, `terraform validate` across `staging` & `production`, and Trivy IaC config scan (no AWS credentials needed). |
| `terraform-plan.yml` | Manual (`workflow_dispatch`) | Assumes an AWS IAM role via GitHub OIDC and runs `terraform plan` for the selected environment. |
| `terraform-apply.yml` | Manual (`workflow_dispatch`) | Runs `terraform apply` inside a protected GitHub Environment (`staging` or `production`). |

## Required GitHub Environment Variables

Create `staging` and `production` environments under **Settings → Environments** (enable required reviewers for `production`) and configure:

- `AWS_REGION` — Target AWS region (e.g., `ap-southeast-1`)
- `AWS_TERRAFORM_ROLE_ARN` — IAM role ARN trusting GitHub OIDC (`token.actions.githubusercontent.com`)
- `TF_STATE_BUCKET` — Remote state S3 bucket name
- `TF_LOCK_TABLE` — Remote state DynamoDB lock table name
