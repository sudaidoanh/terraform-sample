variable "name_prefix" {
  type        = string
  description = "Prefix for resource names."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID."
}

variable "ingress_cidrs" {
  type        = list(string)
  description = "CIDR blocks allowed to reach the load balancer."
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
