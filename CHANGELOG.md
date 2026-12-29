# Changelog

All notable changes to this Terraform reference architecture are documented here.

## [2.1.0](https://github.com/sudaidoanh/terraform-sample/compare/v2.0.0...v2.1.0) (2026-12-29)


### Features

* **verification:** Floci AWS & Azure live local verification, evidence & ECR/S3 fixes ([#1](https://github.com/sudaidoanh/terraform-sample/issues/1)) ([b9753cd](https://github.com/sudaidoanh/terraform-sample/commit/b9753cd6dc528a4d816383c3c90f920aa0cf803d))

## [v2.0.0] - 2026-12-29

### Added — Phase 2: Azure Reference Architecture (`azurerm ~> 4.0`)
- **9 hardened reusable Azure modules** under `modules/azure/`:
  - `network` — Segmented VNet, delegated subnets (Container Apps & PostgreSQL Flexible Server), Private Endpoints subnet + deny-default NSG, Standard NAT Gateway, and linked Private DNS Zones.
  - `container-apps` — VNet-integrated Container Apps Environment, User-Assigned Managed Identity, HTTPS-only ingress, replica scaling, and immutable image tag validation.
  - `container-registry` — Hardened ACR (`admin_enabled = false`, anonymous pull disabled, Premium untagged retention, scoped `AcrPull` RBAC).
  - `postgresql` — Private VNet-integrated PostgreSQL 16 Flexible Server (`public_network_access_enabled = false`, `require_secure_transport = ON`, optional `ZoneRedundant` HA & geo-redundant backups).
  - `redis` — TLS 1.2 Azure Cache for Redis (`non_ssl_port_enabled = false`, Entra ID authentication enabled).
  - `service-bus` — TLS 1.2 Service Bus Namespace (Entra ID RBAC default) + workload-isolated queues with dead-lettering on expiration.
  - `storage` — HTTPS-only TLS 1.2 Storage Account (`allow_nested_items_to_be_public = false`, `shared_access_key_enabled = false`, versioning, soft-delete, private containers).
  - `key-vault` — Azure RBAC Key Vault (`rbac_authorization_enabled = true`, purge protection, default-deny network ACLs, zero plaintext secrets in Terraform state).
  - `observability` — Log Analytics Workspace, workspace-based Application Insights, Action Group, and metric alert rules for PostgreSQL CPU and Service Bus Dead-Lettered messages.
- **Isolated Azure environment roots** (`environments/azure-staging`, `environments/azure-production`) with `backend "azurerm" {}` Entra ID auth examples and production HA guardrails.
- **Standalone runnable Azure example** (`examples/azure-container-api`) and cross-platform Bash state bootstrap scripts (`scripts/bootstrap-aws-backend.sh`, `scripts/bootstrap-azure-backend.sh`).
- **5 native `mock_provider "azurerm"` test suites** (`network`, `key-vault`, `storage`, `service-bus`, `environments/azure-production`), bringing total native tests to **10 suites**.
- **CI upgrades:** Added official `tflint-ruleset-azurerm` plugin and extended `Format & Validate`, `Terraform Unit Tests`, `TFLint`, and `Trivy` scans across both AWS and Azure.

## [v1.0.0] - 2026-12-27

### Added — Phase 1: AWS Reference Architecture (`aws ~> 5.0`)
- 15 hardened reusable AWS modules (`alb`, `dns`, `ecr`, `ecs`, `eks`, `elasticache`, `network`, `observability`, `rds`, `s3`, `secrets`, `security`, `sqs`, `static-site`, `waf`).
- Isolated `environments/staging` and `environments/production` roots with S3 + DynamoDB state bootstrap.
- 3 standalone AWS examples (`minimal-ecs-api`, `static-frontend`, `eks-baseline`), 5 native `mock_provider "aws"` test suites, TFLint, Trivy, and Infracost workflows.
