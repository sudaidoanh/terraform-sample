variable "name_prefix" {
  type        = string
  description = "Prefix for bucket names."
}

variable "buckets" {
  description = "Map of logical bucket names to bucket options."
  type = map(object({
    name          = optional(string)
    purpose       = optional(string)
    force_destroy = optional(bool)
  }))
  default = {}
}

variable "force_destroy" {
  type        = bool
  description = "Default force_destroy value."
}

variable "enable_versioning" {
  type        = bool
  description = "Enable S3 bucket versioning."
}

variable "enable_encryption" {
  type        = bool
  description = "Enable S3 server-side encryption."
}

variable "block_public_access" {
  type        = bool
  description = "Block public access on S3 buckets."
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
