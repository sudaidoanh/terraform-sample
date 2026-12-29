# Local Multi-Cloud Verification & Evidence (Floci AWS + Floci Azure)

To prove that these modules do more than pass static `terraform validate`, this repository is verified across **three complementary layers** — all reproducible locally with **zero cloud spend** and **zero weakening of production security defaults**:

1. **Static & Policy Gates:** `terraform fmt -check -recursive`, `terraform validate` across all 8 environments/examples, `TFLint` (Terraform + AWS + AzureRM rulesets), and `Trivy` (`CRITICAL` fail gate).
2. **Native Unit & Production Guardrail Tests (`12 suites / 23 assertions`):** `terraform test` using `mock_provider "aws"` and `mock_provider "azurerm"` covering security defaults and production rejection guardrails.
3. **Live Local Cloud Emulation (Floci):** Real `terraform apply`, zero-drift idempotency re-apply, and live SigV4 data-plane / ARM REST assertions against:
   - **Floci AWS** (`floci/floci:latest` on `http://localhost:4566`) — 5 AWS modules, **31 live resources**
   - **Floci Azure** (`floci/floci-az:latest` on `https://localhost:4577`, TLS enabled) — 4 Azure modules, **14 live resources**

> **Sequential Execution Policy:** Local simulators are always run **one cloud at a time** (stop `Floci-for-aws` before starting `Floci-for-azure`) to keep host memory usage minimal and ensure clean port/network isolation.

---

## Real Module Bugs Caught by Live Floci Testing

Running real `terraform apply` against Floci caught an edge case that static `validate` alone did not catch:

- **`modules/ecr` & `modules/s3` optional name fallback (`try` vs `coalesce`):** `optional(string)` defaults to `null`, which `try(each.value.name, fallback)` does **not** treat as an error. When callers omitted `name`, Terraform attempted to pass `null` to `aws_ecr_repository.name` and `aws_s3_bucket.bucket`. Fixed to `coalesce(try(each.value.name, null), fallback)` and pinned permanently with new native regression tests in [`modules/ecr/tests/ecr.tftest.hcl`](../modules/ecr/tests/ecr.tftest.hcl) and [`modules/s3/tests/s3.tftest.hcl`](../modules/s3/tests/s3.tftest.hcl).

---

## 1. AWS Live Verification (`Floci AWS :4566`)

**Modules applied live:** `modules/network`, `modules/s3`, `modules/sqs`, `modules/secrets`, `modules/ecr` (**31 resources**).

### Live `terraform apply` (31 Added, 0 Changed, 0 Destroyed)

![AWS Live Terraform Apply on Floci](./evidence/01-aws-floci-apply.png)

### Idempotency Check (0 Drift) & Live SigV4 Data-Plane Smoke Checks

Verified directly against `http://localhost:4566` using signed AWS SigV4 requests:
- **S3 (`floci-demo-uploads`):** `PutObject` + `GetObject` round-trip (`HTTP 200/200`) with AES-256 SSE, Versioning, and Public Access Block active.
- **SQS (`floci-demo-relay-fast` + paired `-dlq`):** `SendMessage` + `ReceiveMessage` round-trip with paired Dead-Letter Queue ARN verified.
- **Secrets Manager (`floci-demo/auth/jwt-signing-key`):** `DescribeSecret` confirmed container provisioned out-of-band with zero plaintext stored in Terraform state.

![AWS Live Data-Plane & Idempotency Verification](./evidence/02-aws-floci-verify.png)

---

## 2. Azure Live Verification (`Floci AZ :4577`, TLS Enabled)

**Modules applied live:** `modules/azure/network`, `modules/azure/storage`, `modules/azure/key-vault`, `modules/azure/service-bus` + `azurerm_resource_group` (**14 resources**, `hashicorp/azurerm v4.81.0`).

> **Zero Host Cert-Store Mutation:** Terraform runs inside an ephemeral `hashicorp/terraform:1.9.8` Linux container sharing `floci-az`'s network namespace with `SSL_CERT_FILE` pointed at the exported local CA (`./certs/floci-az.crt`), and `extra_hosts` resolving `<vault>.vault.azure.net` to `127.0.0.1` for `azurerm_key_vault`'s post-create DNS check. Works identically on macOS, Linux, and Windows Git Bash.

### Live `terraform apply` (14 Added, 0 Changed, 0 Destroyed)

![Azure Live Terraform Apply on Floci AZ](./evidence/03-azure-floci-apply.png)

### Idempotency Check (0 Drift) & 8 Live ARM REST Assertions

Verified directly against `https://localhost:4577` ARM endpoints:
- **Resource Group & VNet:** `flociaze2e-rg` (`southeastasia`) + `flociaze2e-vnet` with all 3 delegated subnets (`snet-apps`, `snet-db`, `snet-pe`).
- **Storage Account & Containers:** `flociaze2e01st` enforcing `minimumTlsVersion = TLS1_2`, `supportsHttpsTrafficOnly = true`, and private `uploads`/`exports` containers.
- **Key Vault:** `flociaze2e01-kv` enforcing `enableRbacAuthorization = true`, `enablePurgeProtection = true`, and `publicNetworkAccess = Disabled`.
- **Service Bus & Queues:** `sb-flociaze2e-01` (`Standard`) + `relay-fast` & `pdf-batch` queues with `deadLetteringOnMessageExpiration = true`.

![Azure Live ARM Verification & Idempotency](./evidence/04-azure-floci-verify.png)

---

## 3. Multi-Cloud Native `terraform test` Suites (12/12 Passing)

All **12 native test suites (23 assertions)** run in seconds with zero cloud credentials via `mock_provider "aws"` and `mock_provider "azurerm"`:

![Multi-Cloud Native Terraform Unit Tests](./evidence/05-multicloud-ci-tests.png)

---

## Multi-Cloud Verification Compatibility Matrix (All 24 Modules)

| Cloud | Module | Live Floci Apply | Live Data-Plane / ARM Check | Native `terraform test` | TFLint + Trivy CI | Notes |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| **AWS** | `modules/network` | Yes (13 res) | VPC + Subnets + Routes | Yes (2 runs) | Yes | Multi-AZ VPC, IGW, public/private subnets |
| **AWS** | `modules/s3` | Yes (10 res) | SigV4 Put/Get (`200/200`) | Yes (3 runs) | Yes | Caught & fixed `coalesce(try(...))` bug |
| **AWS** | `modules/sqs` | Yes (4 res) | SigV4 Send/Recv + DLQ | Yes (1 run) | Yes | Workload queues + paired `-dlq` |
| **AWS** | `modules/secrets` | Yes (2 res) | `DescribeSecret` | Yes (2 runs) | Yes | Zero plaintext secret values in state |
| **AWS** | `modules/ecr` | Yes (2 res) | Immutable + Lifecycle | Yes (2 runs) | Yes | Caught & fixed `coalesce(try(...))` bug |
| **AWS** | `modules/ecs` | — | — | Yes (1 run) | Yes | Managed Fargate runtime validated via mock tests |
| **AWS** | `modules/alb`, `security`, `waf`, `dns`, `static-site` | — | — | Prod guardrail | Yes | Validated via root `plan`/`validate` + CI |
| **AWS** | `modules/rds`, `elasticache`, `eks`, `observability` | — | — | Prod guardrail | Yes | Managed DB/K8s control planes validated via mock tests |
| **Azure** | `modules/azure/network` | Yes (6 res) | ARM VNet + 3 Subnets | Yes (2 runs) | Yes | Delegated subnets + NSG association |
| **Azure** | `modules/azure/storage` | Yes (3 res) | ARM TLS 1.2 + Containers | Yes (2 runs) | Yes | HTTPS-only + private `uploads`/`exports` |
| **Azure** | `modules/azure/key-vault` | Yes (1 res) | ARM RBAC + Purge + Deny | Yes (2 runs) | Yes | Uses `extra_hosts` for local vault DNS check |
| **Azure** | `modules/azure/service-bus` | Yes (3 res) | ARM Namespace + 2 Queues | Yes (2 runs) | Yes | Dead-lettering verified on `relay-fast` & `pdf-batch` |
| **Azure** | `modules/azure/container-registry` | Opt-in* | — | Prod guardrail | Yes | *`floci-az` ACR requires `/var/run/docker.sock`; omitted from rootless harness |
| **Azure** | `modules/azure/container-apps`, `postgresql`, `redis`, `observability` | — | — | Prod guardrail (3 runs) | Yes | Managed PaaS control planes validated via mock tests + AzureRM TFLint |

---

## Reproducing Locally

All validation commands work on **macOS, Linux, and Windows (Git Bash)**:

```bash
# 1. Static formatting, multi-cloud validate, and all 12 native unit test suites
make fmt-check
make validate
make test

# 2. Live AWS verification (Floci AWS on :4566)
docker run -d --name floci-aws -p 4566:4566 floci/floci:latest
# Point AWS provider endpoints to http://localhost:4566 (skip credential/metadata checks)
# Run terraform apply + SigV4 smoke checks, then stop & remove floci-aws before Azure.

# 3. Live Azure verification (Floci AZ on :4577, TLS enabled)
docker run -d --name floci-az -p 4577:4577 \
  -e FLOCI_AZ_TLS_ENABLED=true -e FLOCI_AZ_HOSTNAME=localhost \
  floci/floci-az:latest
# Export local CA cert from container, set ARM_METADATA_HOSTNAME=localhost:4577 + SSL_CERT_FILE
# Run terraform apply + ARM GET assertions, then stop & remove floci-az.
```
