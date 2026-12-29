variable "name_prefix" {
  type        = string
  description = "Prefix for repository names."
}

variable "repositories" {
  description = "ECR repositories keyed by logical name."
  type = map(object({
    name                 = optional(string)
    image_tag_mutability = optional(string, "IMMUTABLE")
    scan_on_push         = optional(bool, true)
    force_delete         = optional(bool, false)
    lifecycle_policy = optional(object({
      max_image_count = optional(number, 30)
    }), {})
  }))
  default = {}
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
