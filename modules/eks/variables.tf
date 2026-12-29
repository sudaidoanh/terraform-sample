variable "name_prefix" {
  type        = string
  description = "Prefix for resource names."
}

variable "subnet_ids" {
  type        = list(string)
  description = "Subnet IDs for EKS control plane and node groups."
}

variable "cluster_version" {
  type        = string
  description = "EKS Kubernetes version."
  default     = "1.30"
}

variable "endpoint_public_access" {
  type        = bool
  description = "Whether the EKS API endpoint is publicly reachable."
  default     = true
}

variable "endpoint_private_access" {
  type        = bool
  description = "Whether the EKS API endpoint is privately reachable."
  default     = true
}

variable "public_access_cidrs" {
  type        = list(string)
  description = "CIDR blocks allowed to access the public EKS API endpoint."
  default     = ["0.0.0.0/0"]
}

variable "node_groups" {
  description = "Managed node groups keyed by logical name."
  type = map(object({
    instance_types = optional(list(string), ["t3.medium"])
    capacity_type  = optional(string, "ON_DEMAND")
    min_size       = optional(number, 1)
    max_size       = optional(number, 3)
    desired_size   = optional(number, 1)
    disk_size      = optional(number, 30)
  }))
  default = {}
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
