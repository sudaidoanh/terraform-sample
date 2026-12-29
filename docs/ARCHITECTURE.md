# Architecture & Design Guide

## Why Isolated Environment Roots?

Rather than driving all environments through a single root state file or untyped JSON manifests, this repository separates **reusable modules** (`modules/`) from **live environment roots** (`environments/staging`, `environments/production`):

1. **Blast-Radius Isolation:** A state lock, drift, or configuration change in `staging` cannot touch `production` state.
2. **Compile-Time Type Safety:** Every module and environment root uses strict HCL types (`object`, `map`, `list`) and `validation` blocks caught during `terraform validate` and `plan`.
3. **Environment-Specific Guardrails:** Production defaults enforce Multi-AZ RDS, per-AZ NAT Gateways, deletion protection, disabled ECS Exec, and immutable ECR tags.

## Network & Security Boundaries

- **Public Tier:** Application Load Balancer only (`map_public_ip_on_launch = false` on public subnets).
- **Private Tier:** ECS Fargate tasks, Amazon RDS instances, and optional EKS worker nodes live strictly inside private subnets with outbound access via NAT Gateways.
- **Least-Privilege IAM:** Each ECS service receives its own dedicated task IAM role scoped only to its explicitly declared secret ARNs and custom statements.
- **Secrets Lifecycle:** Terraform creates AWS Secrets Manager containers (`modules/secrets`) and grants IAM read access; actual secret payloads are populated out-of-band so plaintext credentials never enter Git or `terraform.tfstate`.
