# Azure Storage Module (`modules/azure/storage`)

Provisions a private, hardened **Azure Storage Account** and private blob containers (Azure counterpart to `modules/s3`).

## Security Defaults
- `https_traffic_only_enabled = true`, `min_tls_version = "TLS1_2"`.
- `allow_nested_items_to_be_public = false` and `container_access_type = "private"`.
- `shared_access_key_enabled = false` by default to encourage Microsoft Entra ID / Managed Identity RBAC.
- Blob versioning, soft-delete retention, and default-deny network rules enabled.
