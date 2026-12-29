variable "name_prefix" {
  type        = string
  description = "Prefix for resource names."
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC."

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "availability_zones" {
  type        = list(string)
  description = "Availability zones. If empty, Terraform reads available zones."
  default     = []
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "Public subnet CIDRs."
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "Private subnet CIDRs."
}

variable "enable_nat_gateway" {
  type        = bool
  description = "Whether to create NAT gateways for private subnets."
}

variable "single_nat_gateway" {
  type        = bool
  description = "Whether to create one shared NAT gateway instead of one per AZ."
}

variable "map_public_ip_on_launch" {
  type        = bool
  description = "Auto-assign public IPs on launch in public subnets (false recommended for ALB-only public subnets)."
  default     = false
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
