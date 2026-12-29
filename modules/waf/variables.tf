variable "name_prefix" {
  type        = string
  description = "Prefix for WAFv2 resource names."
}

variable "scope" {
  type        = string
  description = "WAFv2 scope: REGIONAL (for ALB) or CLOUDFRONT."
  default     = "REGIONAL"

  validation {
    condition     = contains(["REGIONAL", "CLOUDFRONT"], var.scope)
    error_message = "scope must be REGIONAL or CLOUDFRONT."
  }
}

variable "rate_limit" {
  type        = number
  description = "Maximum requests per 5-minute window per source IP."
  default     = 2000

  validation {
    condition     = var.rate_limit >= 100
    error_message = "rate_limit must be at least 100 requests per 5-minute window."
  }
}

variable "resource_arns" {
  type        = map(string)
  description = "Map of static logical names to regional resource ARNs (such as { alb = module.alb.arn }) to associate with this WAF ACL."
  default     = {}
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
