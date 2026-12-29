variable "name_prefix" {
  type        = string
  description = "Prefix for resource names."
}

variable "sites" {
  description = "Static frontend sites keyed by logical name."
  type = map(object({
    bucket_name              = optional(string)
    aliases                  = optional(list(string), [])
    certificate_arn          = optional(string)
    default_root_object      = optional(string, "index.html")
    price_class              = optional(string, "PriceClass_100")
    enable_ipv6              = optional(bool, true)
    force_destroy            = optional(bool, false)
    error_response_page_path = optional(string, "/index.html")
  }))
  default = {}
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
