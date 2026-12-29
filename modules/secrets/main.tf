# Terraform manages AWS Secrets Manager containers and IAM access only.
# Populate secret payloads out-of-band (AWS CLI, CI/CD, or Vault) so plaintext
# credentials are never persisted in Terraform state.

resource "aws_secretsmanager_secret" "this" {
  for_each = var.secrets

  name                    = "${var.name_prefix}/${each.key}"
  description             = coalesce(each.value.description, "Managed secret for ${each.key}")
  kms_key_id              = each.value.kms_key_id
  recovery_window_in_days = each.value.recovery_window_in_days

  tags = merge(var.tags, {
    Name = "${var.name_prefix}/${each.key}"
  })
}
