# Multi-Cloud Terraform Reference Architecture (AWS + Azure)

[![Terraform CI](https://github.com/sudaidoanh/terraform-sample/actions/workflows/terraform-ci.yml/badge.svg)](https://github.com/sudaidoanh/terraform-sample/actions/workflows/terraform-ci.yml)
[![Release](https://img.shields.io/github/v/release/sudaidoanh/terraform-sample?style=flat-square&color=053758)](https://github.com/sudaidoanh/terraform-sample/releases)
[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.6-7B42BC?style=flat-square&logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)
[![AWS Provider](https://img.shields.io/badge/AWS_Provider-~%3E5.0-FF9900?style=flat-square&logo=amazonwebservices&logoColor=white)](https://registry.terraform.io/providers/hashicorp/aws/latest)
[![AzureRM Provider](https://img.shields.io/badge/AzureRM_Provider-~%3E4.0-0078D4?style=flat-square&logo=microsoftazure&logoColor=white)](https://registry.terraform.io/providers/hashicorp/azurerm/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-10B981?style=flat-square)](./LICENSE)

A production-grade, modular **Multi-Cloud Terraform Reference Architecture for AWS and Azure** featuring **24 hardened reusable modules** (15 AWS + 9 Azure), isolated environment state roots (`staging`/`production` & `azure-staging`/`azure-production`), **12 native `terraform test` suites** (`mock_provider "aws"` & `mock_provider "azurerm"`), **live local Floci verification evidence (AWS + Azure)**, **TFLint (AWS + AzureRM rulesets)**, **Trivy** CI security gates, **Infracost** PR estimation, and standalone runnable examples.

---

## Architecture Overview

### AWS Reference Architecture (`v1.0.0`)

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

### Azure Reference Architecture (`v2.0.0`)

```mermaid
flowchart TD
    Users["End Users & API Clients"] --> Ingress["HTTPS-Only Ingress\nTLS 1.2+ · Managed Identity"]

    subgraph VNet["Azure VNet (Delegated Subnets · NAT Gateway · Private DNS Zones)"]
        direction LR
        Ingress --> ACA["Azure Container Apps\nVNet-Integrated · Replica Scaling"]
        ACA --> PG[("PostgreSQL 16 Flexible\nPrivate · TLS · Zone-Redundant HA")]
        ACA --> Redis[("Azure Cache for Redis\nTLS 1.2 · Entra ID Auth")]
        ACA --> SB["Azure Service Bus\nWorkload Queues + Dead-Letter"]
        ACA --> Blob[("Private Storage Account\nTLS 1.2 · Versioned · RBAC")]
        ACA --> KV["Azure Key Vault\nRBAC · Purge Protection · Deny ACL"]
    end

    ACR["Azure Container Registry\nAdmin Disabled · AcrPull RBAC"] --> ACA
    VNet --> Mon["Azure Observability\nLog Analytics · App Insights · Alerts"]
```

---

## Engineering Highlights

- **Isolated Multi-Cloud State Roots:** Independent remote state roots for `staging`, `production` (AWS S3 + DynamoDB locking) and `azure-staging`, `azure-production` (Azure Blob Storage with Entra ID auth) minimize blast radius.
- **Strongly Typed HCL & Validation:** Explicit `object(...)` / `map(...)` schemas with `validation` blocks (CIDR checks, immutable image tags, soft-delete ranges, HA minimum replica guardrails).
- **12 Native `terraform test` Suites (Zero Cloud Credentials Needed):** Native `*.tftest.hcl` unit tests (23 assertions) using `mock_provider "aws"` and `mock_provider "azurerm"` verify security defaults and production guardrails on every push.
- **Live Local Multi-Cloud Verification (Floci):** Core AWS (`network`, `s3`, `sqs`, `secrets`, `ecr` — 31 resources) and Azure (`network`, `storage`, `key-vault`, `service-bus` — 14 resources) modules are verified end-to-end with live `terraform apply`, zero-drift re-apply, and SigV4 / ARM REST checks against local Floci emulators — see [Local Verification & Evidence](./docs/LOCAL_VERIFICATION.md).
- **Zero Plaintext Secrets in State:** Both `modules/secrets` (AWS Secrets Manager) and `modules/azure/key-vault` (Azure RBAC Key Vault) provision containers and scoped IAM/RBAC grants only — secret payloads are populated out-of-band.
- **Automated Multi-Cloud CI Guardrails:** GitHub Actions runs `terraform fmt`, `terraform validate`, `terraform test`, `tflint` (Terraform + AWS + AzureRM rulesets), `Trivy` security scanning, and optional `Infracost` PR breakdowns.

---

## Repository Structure

```text
.
├── .github/workflows/
│   ├── terraform-ci.yml           # fmt, validate, terraform test, tflint (AWS+Azure) & Trivy
│   ├── terraform-plan.yml         # OIDC manual plan per environment
│   ├── terraform-apply.yml        # OIDC protected apply per environment
│   └── infracost.yml              # Optional PR cost breakdown
├── environments/
│   ├── staging/                   # AWS staging root (S3 + DynamoDB state)
│   ├── production/                # AWS HA production root + guardrail tests
│   ├── azure-staging/             # Azure staging root (Blob Storage Entra ID state)
│   └── azure-production/          # Azure HA Zone-Redundant production root + guardrail tests
├── examples/
│   ├── minimal-ecs-api/           # AWS minimal VPC + ALB + ECS Fargate API
│   ├── static-frontend/           # AWS private S3 + CloudFront OAC SPA
│   ├── eks-baseline/              # AWS private multi-AZ EKS cluster baseline
│   └── azure-container-api/       # Azure VNet + Key Vault + Observability + Container Apps
├── modules/
│   ├── alb/ ... waf/              # 15 hardened AWS modules (v1.0.0)
│   └── azure/                     # 9 hardened Azure modules (v2.0.0)
│       ├── container-apps/        # Container Apps Environment, Managed Identity & services
│       ├── container-registry/    # ACR (admin disabled, Premium retention, AcrPull RBAC)
│       ├── key-vault/             # RBAC Key Vault (purge protection, Deny ACL, no state secrets)
│       ├── network/               # VNet, delegated subnets, NSG, NAT Gateway, Private DNS Zones
│       ├── observability/         # Log Analytics, Application Insights & Monitor Metric Alerts
│       ├── postgresql/            # Private PostgreSQL 16 Flexible Server (TLS, Zone-Redundant HA)
│       ├── redis/                 # TLS 1.2 Azure Cache for Redis (Entra ID auth)
│       ├── service-bus/           # TLS 1.2 Service Bus queues + Dead-Lettering
│       └── storage/               # Private TLS 1.2 Storage Account (versioning, soft-delete)
├── scripts/
│   ├── bootstrap-aws-backend.sh   # AWS S3 + DynamoDB remote state bootstrap (macOS/Linux/Git Bash)
│   └── bootstrap-azure-backend.sh # Azure Blob Storage remote state bootstrap (macOS/Linux/Git Bash)
├── CHANGELOG.md
├── .tflint.hcl                    # Terraform + AWS + AzureRM TFLint rulesets
└── Makefile
```

---

## Module Catalog

### AWS Modules (15)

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

### Azure Modules (9) — *New in `v2.0.0`*

| Module | Responsibility | Key Security / Reliability Defaults |
| :--- | :--- | :--- |
| [`modules/azure/network`](./modules/azure/network) | Segmented VNet, delegated subnets, NSG, NAT & Private DNS | CIDR validation, Container Apps & PostgreSQL delegation, deny-default NSG |
| [`modules/azure/container-apps`](./modules/azure/container-apps) | Container Apps Environment, Managed Identity & services | VNet-integrated, HTTPS-only ingress, immutable tag validation, replica scaling |
| [`modules/azure/container-registry`](./modules/azure/container-registry) | Azure Container Registry (ACR) | `admin_enabled = false`, anonymous pull disabled, scoped `AcrPull` RBAC |
| [`modules/azure/postgresql`](./modules/azure/postgresql) | Private PostgreSQL 16 Flexible Server | `public_network_access_enabled = false`, `require_secure_transport = ON`, Zone-Redundant HA |
| [`modules/azure/redis`](./modules/azure/redis) | Azure Cache for Redis | `non_ssl_port_enabled = false`, TLS 1.2, Entra ID auth, private default |
| [`modules/azure/service-bus`](./modules/azure/service-bus) | Async Service Bus Namespace & workload queues | TLS 1.2, Entra ID auth default, dead-lettering on message expiration |
| [`modules/azure/storage`](./modules/azure/storage) | Private Storage Account & blob containers | HTTPS-only, TLS 1.2, `allow_nested_items_to_be_public = false`, versioning & soft-delete |
| [`modules/azure/key-vault`](./modules/azure/key-vault) | Azure Key Vault secret store | `rbac_authorization_enabled = true`, purge protection, Deny ACL, zero plaintext in state |
| [`modules/azure/observability`](./modules/azure/observability) | Log Analytics, Application Insights & Alerts | Retention `>= 30d`, Action Group, PostgreSQL CPU & Service Bus DLQ metric alerts |

---

## Quick Start

### 1. Format, Validate & Run All 12 Native Unit Test Suites (No Cloud Account Needed)

```bash
make fmt-check
make validate
make test
```

### 2. Bootstrap Remote State (macOS / Linux / Git Bash)

- **AWS (S3 + DynamoDB):**
  ```bash
  ./scripts/bootstrap-aws-backend.sh \
    --bucket your-org-tfstate \
    --table your-org-tflocks \
    --region ap-southeast-1
  ```
- **Azure (Blob Storage + Entra ID Auth):**
  ```bash
  ./scripts/bootstrap-azure-backend.sh \
    --resource-group your-org-tfstate-rg \
    --storage-account yourorgtfstatest01 \
    --location southeastasia
  ```

### 3. Plan an Environment (AWS or Azure)

```bash
cd environments/azure-staging   # or environments/staging
cp backend.hcl.example backend.hcl
cp terraform.tfvars.example terraform.tfvars

terraform init -backend-config=backend.hcl
terraform plan -var-file=terraform.tfvars -out=tfplan
```

---

## Live Local Verification & Evidence (Floci AWS + Floci Azure)

Core AWS and Azure modules have been applied and verified live against local **Floci** emulators (`floci/floci` `:4566` and `floci/floci-az` `:4577`, executed sequentially) with zero drift on re-apply and live SigV4 / ARM REST assertions — while keeping all production security defaults intact.

| AWS Live Apply (`31 resources`, 5 modules) | Azure Live ARM Security Checks (`14 resources`, 4 modules) |
| :---: | :---: |
| [![AWS Floci Live Apply](./docs/evidence/01-aws-floci-apply.png)](./docs/LOCAL_VERIFICATION.md#1-aws-live-verification-floci-aws-4566) | [![Azure Floci ARM Verify](./docs/evidence/04-azure-floci-verify.png)](./docs/LOCAL_VERIFICATION.md#2-azure-live-verification-floci-az-4577-tls-enabled) |

See the full **[Local Verification Guide, Compatibility Matrix & All 5 Evidence Captures](./docs/LOCAL_VERIFICATION.md)**.

---

## Documentation

- [Architecture & Layering Guide](./docs/ARCHITECTURE.md)
- [Local Multi-Cloud Verification & Evidence (Floci)](./docs/LOCAL_VERIFICATION.md)
- [Remote State & Locking Setup](./docs/REMOTE_STATE.md)
- [GitHub Actions OIDC CI/CD](./docs/ci/GITHUB_ACTIONS.md)
- [Release Changelog](./CHANGELOG.md)

---

## License

Licensed under the [MIT License](./LICENSE).
