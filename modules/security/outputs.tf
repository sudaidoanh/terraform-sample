output "alb_security_group_id" {
  value       = aws_security_group.alb.id
  description = "Security group ID for the application load balancer."
}
