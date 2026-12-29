output "vpc_id" {
  value       = aws_vpc.this.id
  description = "VPC ID."
}

output "vpc_cidr" {
  value       = aws_vpc.this.cidr_block
  description = "VPC CIDR."
}

output "public_subnet_ids" {
  value       = [for idx in range(length(var.public_subnet_cidrs)) : aws_subnet.public[tostring(idx)].id]
  description = "Public subnet IDs ordered by AZ index."
}

output "private_subnet_ids" {
  value       = [for idx in range(length(var.private_subnet_cidrs)) : aws_subnet.private[tostring(idx)].id]
  description = "Private subnet IDs ordered by AZ index."
}

output "nat_gateway_ids" {
  value       = aws_nat_gateway.this[*].id
  description = "NAT gateway IDs."
}
