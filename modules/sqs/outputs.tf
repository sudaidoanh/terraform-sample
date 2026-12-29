output "queue_urls" {
  value       = { for k, q in aws_sqs_queue.this : k => q.url }
  description = "SQS queue URLs keyed by logical name."
}

output "queue_arns" {
  value       = { for k, q in aws_sqs_queue.this : k => q.arn }
  description = "SQS queue ARNs keyed by logical name."
}

output "dlq_arns" {
  value       = { for k, q in aws_sqs_queue.dlq : k => q.arn }
  description = "Dead-letter queue ARNs keyed by logical name."
}
