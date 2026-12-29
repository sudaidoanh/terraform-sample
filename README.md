# AWS Terraform Reference Architecture

[![Terraform CI](https://github.com/sudaidoanh/terraform-sample/actions/workflows/terraform-ci.yml/badge.svg)](https://github.com/sudaidoanh/terraform-sample/actions/workflows/terraform-ci.yml)
[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.6-7B42BC?style=flat-square&logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)
[![AWS Provider](https://img.shields.io/badge/AWS_Provider-~%3E5.0-FF9900?style=flat-square&logo=amazonwebservices&logoColor=white)](https://registry.terraform.io/providers/hashicorp/aws/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-10B981?style=flat-square)](./LICENSE)

A production-grade, modular **Terraform reference architecture for AWS** built with isolated environment state roots (`staging` and `production`), **15 hardened reusable modules**, native **`terraform test`** suites (mock AWS provider), **TFLint + Trivy** CI guardrails, **Infracost** PR estimation, and standalone runnable examples.

---

## Architecture Overview

```mermaid
flowchart TD
    Users["End Users & API Clients"] --> DNS["Route 53 DNS (Optional)"]
    DNS --> CF["CloudFront + OAC"]
    DNS --> WAF["AWS WAFv2\nManaged Rules · Rate Limit"]
    WAF --> ALB["Application Load Balancer\nTLS 1.3 · Invalid Header Drop"]

    CF --> StaticS3[("Private S3\nStatic Site")]

    subgraph VPC["AWS VPC (Multi-AZ · Flow Logs · S3/Interface Endpoints)"]
        direction LR
        ALB --> ECS["ECS Fargate Services\nCircuit Breaker · Auto Scaling"]
        ECS --> RDS[("Private RDS\nEncrypted · Multi-AZ")]
        ECS --> Redis[("ElastiCache Redis\nTLS · At-Rest Encrypted")]
        ECS --> SQS["Amazon SQS + DLQ\nEncrypted Async Workers"]
        ECS --> S3[("Private S3\nSSE · Versioned")]
        ECS --> Secrets["Secrets Manager\nARNs Only (No State Leaks)"]
        EKS["Optional EKS Cluster\nPrivate Subnets · Audit Logs"]
    end

    ECR["Amazon ECR\nImmutable Tags · Scan on Push"] --> ECS
    VPC --> Obs["AWS-Native Observability\nCloudWatch Alarms · Dashboard · SNS"]
```

---

## Engineering Highlights

- **Isolated Environment Roots:** `environments/staging` and `environments/production` each own an independent remote state file (S3 + DynamoDB locking) to isolate blast radius.
- **Strongly Typed HCL & Validation:** Explicit `object(...)` / `map(...)` schemas with `validation` blocks across modules and roots.
- **Automated `terraform test` Suites:** Native `*.tftest.hcl` unit tests using `mock_provider "aws"` verify security defaults, CIDR validation, ECS circuit breaker/autoscaling, SQS DLQs, and production guardrails on every push — without requiring AWS credentials.
- **Zero Plaintext Secrets in State:** `modules/secrets` provisions AWS Secrets Manager containers and scoped IAM access only; secret values are populated out-of-band.
- **Cost & Reliability Built In:**
  - Free **S3 Gateway Endpoint** and optional **AWS Interface Endpoints** (`ecr.api`, `ecr.dkr`, `secretsmanager`, `logs`) cut NAT Gateway transfer costs.
  - **ECS Deployment Circuit Breaker** with automatic rollback + CPU/Memory target-tracking Auto Scaling.
  - **AWS-Native Observability** (CloudWatch Alarms, Dashboard, encrypted SNS alerts) + **AWS WAFv2** edge protection.
  - **GitHub Actions CI** running `terraform fmt`, `terraform validate`, `terraform test`, `tflint` (AWS ruleset), `Trivy` security scan, and optional `Infracost` PR breakdowns.

---

## Repository Structure

```text
.
├── .github/workflows/
│   ├── terraform-ci.yml        # fmt, validate, terraform test, tflint & Trivy
│   ├── terraform-plan.yml      # OIDC manual plan per environment
│   ├── terraform-apply.yml     # OIDC protected apply per environment
│   └── infracost.yml           # Optional PR cost breakdown (when API key is set)
├── environments/
│   ├── staging/                # Cost-optimized staging root + tests & tfvars example
│   └── production/             # HA production root + guardrail tests & tfvars example
├── examples/
│   ├── minimal-ecs-api/        # Minimal VPC + ALB + ECS Fargate API with autoscaling
│   ├── static-frontend/        # Standalone private S3 + CloudFront OAC SPA
│   └── eks-baseline/           # Private multi-AZ EKS cluster baseline
├── modules/                    # 15 single-responsibility reusable AWS modules
│   ├── alb/                    # ALB, IP target group, invalid-header drop & TLS 1.3
│   ├── dns/                    # Route 53 hosted zone & ALB alias records
│   ├── ecr/                    # Encrypted ECR repositories & lifecycle retention
│   ├── ecs/                    # ECS Fargate, circuit breaker, autoscaling & scoped IAM
│   ├── eks/                    # Amazon EKS cluster & managed node groups
│   ├── elasticache/            # Private encrypted Redis (TLS + Multi-AZ failover)
│   ├── network/                # Multi-AZ VPC, NAT, S3/Interface endpoints & Flow Logs
│   ├── observability/          # CloudWatch Alarms, Dashboard & encrypted SNS alerts
│   ├── rds/                    # Private encrypted RDS (PostgreSQL/MySQL/MariaDB)
│   ├── s3/                     # Private encrypted & versioned S3 buckets
│   ├── secrets/                # Secrets Manager containers (no plaintext in state)
│   ├── security/               # Shared edge security groups
│   ├── sqs/                    # Encrypted Standard/FIFO SQS queues + DLQs
│   ├── static-site/            # Private S3 + CloudFront OAC (CachingOptimized)
│   └── waf/                    # AWS WAFv2 (managed rule sets + IP rate limiting)
├── scripts/
│   └── bootstrap-backend.ps1   # One-time S3 state bucket & DynamoDB lock bootstrap
├── docs/
│   ├── ARCHITECTURE.md
│   ├── REMOTE_STATE.md
│   └── ci/GITHUB_ACTIONS.md
├── .tflint.hcl
├── .terraform-docs.yml
├── .pre-commit-config.yaml
├── .trivyignore
├── Makefile
└── LICENSE
```

---

## Module Catalog (15 AWS Modules)

| Module | Responsibility | Key Security / Reliability Defaults |
| :--- | :--- | :--- |
| [`modules/network`](./modules/network) | Multi-AZ VPC, subnets, IGW, NAT, Endpoints & Flow Logs | CIDR validation, `map_public_ip_on_launch = false`, free S3 Gateway Endpoint |
| [`modules/security`](./modules/security) | Edge ALB security groups | Explicit ingress CIDRs on ports 80/443 |
| [`modules/alb`](./modules/alb) | Public ALB, target group, HTTP/HTTPS listeners | `drop_invalid_header_fields = true`, TLS 1.3 policy, HTTP → HTTPS redirect |
| [`modules/waf`](./modules/waf) | Edge WAFv2 protection | AWS Managed Common & Bad Inputs rules + configurable IP rate limiting |
| [`modules/dns`](./modules/dns) | Route 53 zone & alias records | Supports existing or managed public hosted zones |
| [`modules/ecr`](./modules/ecr) | Container image registries | `IMMUTABLE` tags, scan-on-push, AES-256 encryption, lifecycle cleanup |
| [`modules/ecs`](./modules/ecs) | ECS Fargate cluster, services & autoscaling | Circuit breaker + rollback, CPU/Memory scaling, port-scoped SG, least-privilege IAM |
| [`modules/rds`](./modules/rds) | Managed relational databases | Private subnets, encrypted storage, AWS-managed password, Multi-AZ |
| [`modules/elasticache`](./modules/elasticache) | Managed Redis clusters | Private subnets, TLS in-transit & at-rest encryption, Multi-AZ failover |
| [`modules/sqs`](./modules/sqs) | Async message queues | SSE enabled, paired Dead-Letter Queues (`-dlq`), FIFO support |
| [`modules/s3`](./modules/s3) | Application & audit storage buckets | AES-256 SSE, versioning, `BucketOwnerEnforced`, Public Access Block |
| [`modules/static-site`](./modules/static-site) | Static SPA frontend hosting | Private S3 + CloudFront OAC, `CachingOptimized` policy, HTTPS redirect |
| [`modules/secrets`](./modules/secrets) | Secrets Manager containers | Zero plaintext secret values stored in Terraform state |
| [`modules/eks`](./modules/eks) | Optional Kubernetes cluster & node groups | Private subnets, full 5-type control-plane audit logging |
| [`modules/observability`](./modules/observability) | AWS-native monitoring & alerting | Encrypted SNS topic, ALB/ECS/RDS CloudWatch Alarms & Overview Dashboard |

---

## Quick Start

### Prerequisites
- [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.6.0` (`>= 1.7.0` for `terraform test` mock providers)
- Optional local dev tools: `tflint`, `terraform-docs`, `pre-commit`

### 1. Format, Validate & Run Native Unit Tests (No AWS Account Needed)

```bash
make fmt-check
make validate
make test
```

### 2. Bootstrap Remote State (One-Time Setup)

```powershell
.\scripts\bootstrap-backend.ps1 `
  -BucketName "your-org-terraform-state" `
  -DynamoTableName "your-org-terraform-locks" `
  -Region "ap-southeast-1"
```

### 3. Configure & Plan an Environment

```bash
cd environments/staging
cp backend.hcl.example backend.hcl
cp terraform.tfvars.example terraform.tfvars

terraform init -backend-config=backend.hcl
terraform plan -var-file=terraform.tfvars -out=tfplan
```

---

## Documentation

- [Architecture & Layering Guide](./docs/ARCHITECTURE.md)
- [Remote State & Locking Setup](./docs/REMOTE_STATE.md)
- [GitHub Actions OIDC CI/CD](./docs/ci/GITHUB_ACTIONS.md)

---

## License

Licensed under the [MIT License](./LICENSE).
