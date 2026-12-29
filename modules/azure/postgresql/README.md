# Azure PostgreSQL Flexible Server Module (`modules/azure/postgresql`)

Provisions a private, VNet-integrated **Azure Database for PostgreSQL Flexible Server** (Azure counterpart to `modules/rds`).

## Security & Reliability Defaults
- `public_network_access_enabled = false` inside a delegated VNet subnet with Private DNS resolution.
- `require_secure_transport = ON` and `log_checkpoints = ON` enforced via server configuration.
- Configurable `ZoneRedundant` / `SameZone` High Availability and geo-redundant backups.
