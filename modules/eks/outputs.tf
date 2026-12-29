output "cluster_name" {
  value       = aws_eks_cluster.this.name
  description = "EKS cluster name."
}

output "cluster_arn" {
  value       = aws_eks_cluster.this.arn
  description = "EKS cluster ARN."
}

output "cluster_endpoint" {
  value       = aws_eks_cluster.this.endpoint
  description = "EKS cluster endpoint."
}

output "cluster_certificate_authority_data" {
  value       = aws_eks_cluster.this.certificate_authority[0].data
  description = "EKS cluster certificate authority data."
  sensitive   = true
}

output "node_group_names" {
  value       = { for key, group in aws_eks_node_group.this : key => group.node_group_name }
  description = "Managed node group names."
}
