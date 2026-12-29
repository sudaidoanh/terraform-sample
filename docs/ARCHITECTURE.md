# Architecture & Design Guide

## Why Isolated Environment Roots?

Rather than driving all environments through a single root state file or untyped JSON manifests, this repository separates **15 single-responsibility reusable modules** (`modules/`) from **live environment roots** (`environments/staging`, `environments/production`) and **standalone examples** (`examples/`):

1. **Blast-Radius Isolation:** A state lock, drift, or configuration change in `staging` cannot impact `production` state.
2. **Compile-Time Type Safety:** Every module and environment root uses strict HCL types (`object`, `map`, `list`) and `validation` blocks verified during `terraform validate` and `terraform test`.
3. **Production-First Defaults:** Production defaults enforce Multi-AZ RDS, Multi-AZ ElastiCache Redis, per-AZ NAT Gateways, VPC Flow Logs, AWS WAFv2, deletion protection, disabled ECS Exec, and immutable ECR tags.

## Network, Cost & Security Boundaries

- **Edge Tier:** Route 53 DNS → AWS WAFv2 (managed rule sets + IP rate limiting) → Public ALB (`drop_invalid_header_fields = true`, TLS 1.3) or CloudFront OAC for static SPAs.
- **Private Tier:** ECS Fargate tasks (with deployment circuit breaker + auto-rollback and CPU/Memory autoscaling), Amazon RDS, ElastiCache Redis, and optional EKS nodes run strictly inside private subnets.
- **NAT Cost Optimization:** A free **S3 Gateway Endpoint** is enabled by default on private route tables, with optional AWS Interface Endpoints (`ecr.api`, `ecr.dkr`, `secretsmanager`, `logs`) to keep container pulls and secret reads off NAT Gateways.
- **Least-Privilege IAM & Zero Plaintext Secrets:** Each ECS service receives a dedicated task role scoped to its explicit secret ARNs; `modules/secrets` manages Secrets Manager containers only so plaintext credentials never enter Git or Terraform state.
- **AWS-Native Observability:** `modules/observability` provisions encrypted SNS alerts, CloudWatch Alarms (ALB 5XX, unhealthy targets, ECS CPU, RDS CPU), and an overview CloudWatch Dashboard purely via Terraform.

## Verification & Testing Strategy

- **Native `terraform test` (`*.tftest.hcl`):** Unit tests with `mock_provider "aws"` validate security invariants, CIDR constraints, ECS circuit breaker/autoscaling, SQS DLQs, and production defaults on every push without AWS credentials.
- **Static Analysis:** GitHub Actions enforces `terraform fmt -check`, `terraform validate`, `tflint` (AWS ruleset), `Trivy` IaC security scanning (with explicitly documented `.trivyignore` edge exceptions), and optional `Infracost` PR cost estimates.
