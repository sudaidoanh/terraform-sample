resource "aws_route53_zone" "this" {
  count = var.create_zone ? 1 : 0

  name = var.zone_name

  tags = merge(var.tags, {
    Name = var.zone_name
  })
}

data "aws_route53_zone" "this" {
  count = var.create_zone ? 0 : 1

  name         = var.zone_name
  private_zone = false
}

locals {
  zone_id = var.create_zone ? aws_route53_zone.this[0].zone_id : data.aws_route53_zone.this[0].zone_id
}

resource "aws_route53_record" "this" {
  for_each = var.records

  zone_id = local.zone_id
  name    = each.value.name == "@" ? var.zone_name : each.value.name
  type    = each.value.type
  ttl     = try(each.value.alias_dns_name, null) == null ? try(each.value.ttl, 300) : null
  records = try(each.value.alias_dns_name, null) == null ? try(each.value.values, []) : null

  dynamic "alias" {
    for_each = try(each.value.alias_dns_name, null) == null ? [] : [1]
    content {
      name                   = each.value.alias_dns_name
      zone_id                = each.value.alias_zone_id
      evaluate_target_health = each.value.evaluate_target_health
    }
  }
}
