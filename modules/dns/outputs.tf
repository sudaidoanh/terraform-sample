output "zone_id" {
  value       = local.zone_id
  description = "Route 53 hosted zone ID."
}

output "name_servers" {
  value       = var.create_zone ? aws_route53_zone.this[0].name_servers : []
  description = "Name servers for newly-created hosted zones."
}

output "record_fqdns" {
  value       = { for key, record in aws_route53_record.this : key => record.fqdn }
  description = "Created record FQDNs."
}
