# AWS Terraform Reference Architecture

[![Terraform CI](https://github.com/sudaidoanh/terraform-sample/actions/workflows/terraform-ci.yml/badge.svg)](https://github.com/sudaidoanh/terraform-sample/actions/workflows/terraform-ci.yml)
[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.6-7B42BC?style=flat-square&logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)
[![AWS Provider](https://img.shields.io/badge/AWS_Provider-~%3E5.0-FF9900?style=flat-square&logo=amazonwebservices&logoColor=white)](https://registry.terraform.io/providers/hashicorp/aws/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-10B981?style=flat-square)](./LICENSE)

A modular, production-oriented **Terraform reference architecture for AWS** featuring isolated environment state roots (`staging` and `production`), strongly typed HCL variables, secure-by-default networking and storage, and GitHub Actions OIDC CI/CD workflows.

---

## Architecture Overview

```mermaid
flowchart TD
    Users["End Users & API Clients"] --> DNS["Route 53 DNS (Optional)"]
    DNS --> CF["CloudFront + OAC"]
    DNS --> ALB["Application Load Balancer\nTLS 1.3 · Invalid Header Drop"]

    CF --> StaticS3[("Private S3\nStatic Site")]

    subgraph VPC["AWS VPC (Multi-AZ Public & Private Subnets)"]
        direction LR
        ALB --> ECS["ECS Fargate Services\nPort-Scoped SG · Least-Privilege IAM"]
        ECS --> RDS[("Private RDS\nEncrypted · Multi-AZ")]
        ECS --> S3[("Private S3\nSSE · Versioned")]
        ECS --> Secrets["Secrets Manager\nARNs Only (No State Leaks)"]
        EKS["Optional EKS Cluster\nPrivate Subnets · Control Plane Logs"]
    end

    ECR["Amazon ECR\nImmutable Tags · Scan on Push"] --> ECS
```

---

## Design Principles

- **Isolated Environment Roots:** `environments/staging` and `environments/production` each own an independent remote state file (S3 + DynamoDB locking) to minimize blast radius.
- **Strongly Typed HCL:** Explicit `object(...)` / `map(...)` variable schemas with `validation` blocks rather than untyped JSON configuration blobs.
- **Zero Plaintext Secrets in State:** `modules/secrets` provisions AWS Secrets Manager containers and scoped IAM read policies only — secret payloads are injected out-of-band (AWS CLI, CI/CD, or Vault).
- **Secure-by-Default AWS Baselines:**
  - Private subnets for ECS Fargate, RDS, and optional EKS workloads; `map_public_ip_on_launch = false` on public subnets.
  - Port-scoped ALB-to-ECS security group rules and per-service IAM task roles.
  - S3 encryption (AES-256), versioning, `BucketOwnerEnforced`, and full Public Access Block on every bucket.
  - CloudFront Origin Access Control (OAC) with AWS Managed `CachingOptimized` policy and TLS 1.2+ enforcement.
  - Production guardrails: per-AZ NAT Gateways, Multi-AZ RDS, deletion protection, immutable ECR tags, and ECS Exec disabled.

---

## Repository Structure

```text
.
├── .github/workflows/
│   ├── terraform-ci.yml        # Automated fmt, validate & Trivy scan on PR/push
│   ├── terraform-plan.yml      # OIDC manual plan per environment
│   └── terraform-apply.yml     # OIDC protected apply per environment
├── environments/
│   ├── staging/                # Isolated staging root + backend & tfvars examples
│   └── production/             # Isolated production root (HA & deletion protection)
├── modules/
│   ├── alb/                    # Application Load Balancer, target group & TLS listener
│   ├── dns/                    # Route 53 hosted zone & ALB alias records
│   ├── ecr/                    # Encrypted ECR repositories & lifecycle cleanup
│   ├── ecs/                    # ECS Fargate cluster, scoped IAM & services
│   ├── eks/                    # Optional Amazon EKS cluster & managed node groups
│   ├── network/                # Multi-AZ VPC, subnets, IGW & NAT Gateways
│   ├── rds/                    # Private encrypted RDS (PostgreSQL/MySQL/MariaDB)
│   ├── s3/                     # Private encrypted & versioned S3 buckets
│   ├── secrets/                # Secrets Manager containers (no plaintext in state)
│   ├── security/               # Shared edge security groups
│   └── static-site/            # Private S3 + CloudFront OAC SPA hosting
├── scripts/
│   └── bootstrap-backend.ps1   # One-time S3 state bucket & DynamoDB lock bootstrap
├── docs/
│   ├── ARCHITECTURE.md
│   ├── REMOTE_STATE.md
│   └── ci/GITHUB_ACTIONS.md
├── Makefile
└── LICENSE
```

---

## Module Catalog

| Module | Responsibility | Key Security / Reliability Defaults |
| :--- | :--- | :--- |
| [`modules/network`](./modules/network) | Multi-AZ VPC, public/private subnets, IGW, NAT Gateways | CIDR validation, `map_public_ip_on_launch = false`, per-AZ NAT option |
| [`modules/security`](./modules/security) | Edge ALB security groups | Explicit ingress CIDRs on ports 80/443 |
| [`modules/alb`](./modules/alb) | Public ALB, IP target group, HTTP/HTTPS listeners | `drop_invalid_header_fields = true`, TLS 1.3 policy, HTTP → HTTPS redirect |
| [`modules/dns`](./modules/dns) | Route 53 zone & alias records | Supports existing or managed hosted zones |
| [`modules/ecr`](./modules/ecr) | Container image registries | `IMMUTABLE` tags, scan-on-push, AES-256 encryption, lifecycle retention |
| [`modules/ecs`](./modules/ecs) | ECS Fargate cluster, task definitions & services | Container Insights, port-scoped SG, per-service IAM task roles |
| [`modules/rds`](./modules/rds) | Managed relational databases | Private subnets, encrypted storage, AWS-managed password, Multi-AZ |
| [`modules/s3`](./modules/s3) | Application & log storage buckets | AES-256 SSE, versioning, `BucketOwnerEnforced`, Public Access Block |
| [`modules/static-site`](./modules/static-site) | Static frontend hosting | Private S3 + CloudFront OAC, `CachingOptimized` policy, HTTPS redirect |
| [`modules/secrets`](./modules/secrets) | Secrets Manager containers | Zero plaintext secret values stored in Terraform state |
| [`modules/eks`](./modules/eks) | Optional Kubernetes control plane & node groups | Private subnets, full 5-type control-plane audit logging |

---

## Quick Start

### Prerequisites
- [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.6.0`
- Authenticated AWS CLI credentials (or GitHub Actions OIDC for CI/CD)

### 1. Validate Locally (No AWS Credentials Required)

```bash
terraform fmt -check -recursive

cd environments/staging
terraform init -backend=false
terraform validate

cd ../production
terraform init -backend=false
terraform validate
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

# Update bucket/domain/ECR image values in backend.hcl and terraform.tfvars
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
