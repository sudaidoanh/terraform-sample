variable "name_prefix" {
  type        = string
  description = "Prefix for SQS queue names."
}

variable "queues" {
  description = "SQS queues keyed by logical name with optional Dead-Letter Queue redrive policies."
  type = map(object({
    fifo_queue                  = optional(bool, false)
    content_based_deduplication = optional(bool, true)
    visibility_timeout_seconds  = optional(number, 60)
    message_retention_seconds   = optional(number, 345600)
    receive_wait_time_seconds   = optional(number, 10)
    enable_dlq                  = optional(bool, true)
    max_receive_count           = optional(number, 5)
    dlq_retention_seconds       = optional(number, 1209600)
  }))
  default = {}
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources."
  default     = {}
}
