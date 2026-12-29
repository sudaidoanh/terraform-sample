variable "name_prefix" {
  type        = string
  description = "Prefix for Secrets Manager resource names."
}

variable "secrets" {
  description = "Map of logical secret keys to AWS Secrets Manager metadata (values are managed out-of-band)."
  type = map(object({
    description             = optional(string)
    kms_key_id              = optional(string)
    recovery_window_in_days = optional(number, 30)
  }))
  default = {}

  validation {
    condition = alltrue([
      for _, s in var.secrets : s.recovery_window_in_days == 0 || (s.recovery_window_in_days >= 7 && s.recovery_window_in_days <= 30)
    ])
    error_message = "recovery_window_in_days must be 0 (force delete) or between 7 and 30 days."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
