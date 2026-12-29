variable "name_prefix" {
  description = "Naming prefix for Azure Container Apps resources."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Azure Resource Group name."
  type        = string
}

variable "infrastructure_subnet_id" {
  description = "VNet subnet ID delegated to Microsoft.App/environments."
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID for Container Apps logs."
  type        = string
}

variable "zone_redundancy_enabled" {
  description = "Enable zone redundancy on the Container Apps Environment."
  type        = bool
  default     = false
}

variable "internal_load_balancer_enabled" {
  description = "Restrict the Container Apps Environment ingress to internal VNet traffic only."
  type        = bool
  default     = false
}

variable "acr_login_server" {
  description = "Optional ACR login server hostname when pulling private images with Managed Identity."
  type        = string
  default     = null
}

variable "services" {
  description = "Map of Container App microservices to deploy."
  type = map(object({
    image            = string
    cpu              = optional(number, 0.5)
    memory           = optional(string, "1Gi")
    min_replicas     = optional(number, 1)
    max_replicas     = optional(number, 4)
    target_port      = optional(number, 8000)
    external_enabled = optional(bool, true)
    env_vars         = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for _, svc in var.services :
      svc.min_replicas >= 0 && svc.max_replicas >= svc.min_replicas && !endswith(svc.image, ":latest")
    ])
    error_message = "Each service must have valid replica bounds and a pinned immutable image tag (never :latest)."
  }
}

variable "tags" {
  description = "Tags applied to resources."
  type        = map(string)
  default     = {}
}
