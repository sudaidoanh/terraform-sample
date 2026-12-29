output "arn" {
  value       = aws_lb.this.arn
  description = "ALB ARN."
}

output "dns_name" {
  value       = aws_lb.this.dns_name
  description = "ALB DNS name."
}

output "zone_id" {
  value       = aws_lb.this.zone_id
  description = "ALB canonical hosted zone ID."
}

output "target_group_arn" {
  value       = aws_lb_target_group.this.arn
  description = "Default target group ARN."
}

output "http_listener_arn" {
  value       = aws_lb_listener.http.arn
  description = "HTTP listener ARN."
}

output "https_listener_arn" {
  value       = try(aws_lb_listener.https[0].arn, null)
  description = "HTTPS listener ARN."
}
