output "cluster_name" {
  value       = aws_ecs_cluster.this.name
  description = "ECS cluster name."
}

output "cluster_arn" {
  value       = aws_ecs_cluster.this.arn
  description = "ECS cluster ARN."
}

output "service_names" {
  value       = { for key, service in aws_ecs_service.service : key => service.name }
  description = "ECS service names by logical service key."
}

output "task_definition_arns" {
  value       = { for key, task in aws_ecs_task_definition.service : key => task.arn }
  description = "Task definition ARNs by logical service key."
}

output "task_role_arns" {
  value       = { for key, role in aws_iam_role.task : key => role.arn }
  description = "Per-service ECS task role ARNs."
}

output "security_group_id" {
  value       = aws_security_group.service.id
  description = "ECS service security group ID."
}
