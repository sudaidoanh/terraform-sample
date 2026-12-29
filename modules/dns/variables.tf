variable "zone_name" {
  type        = string
  description = "Route 53 hosted zone name, for example example.com."
}

variable "create_zone" {
  type        = bool
  description = "Whether to create the hosted zone. If false, an existing public zone is used."
  default     = false
}

variable "records" {
  description = "DNS records keyed by logical name."
  type = map(object({
    name                   = string
    type                   = optional(string, "A")
    ttl                    = optional(number)
    values                 = optional(list(string))
    alias_dns_name         = optional(string)
    alias_zone_id          = optional(string)
    evaluate_target_health = optional(bool, true)
  }))
  default = {}
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
