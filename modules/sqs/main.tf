resource "aws_sqs_queue" "dlq" {
  for_each = {
    for name, q in var.queues : name => q
    if q.enable_dlq
  }

  name                       = "${var.name_prefix}-${each.key}-dlq${each.value.fifo_queue ? ".fifo" : ""}"
  fifo_queue                 = each.value.fifo_queue
  sqs_managed_sse_enabled    = true
  message_retention_seconds  = each.value.dlq_retention_seconds
  visibility_timeout_seconds = each.value.visibility_timeout_seconds

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-${each.key}-dlq"
    Role = "dead-letter-queue"
  })
}

resource "aws_sqs_queue" "this" {
  for_each = var.queues

  name                        = "${var.name_prefix}-${each.key}${each.value.fifo_queue ? ".fifo" : ""}"
  fifo_queue                  = each.value.fifo_queue
  content_based_deduplication = each.value.fifo_queue ? each.value.content_based_deduplication : null
  sqs_managed_sse_enabled     = true
  visibility_timeout_seconds  = each.value.visibility_timeout_seconds
  message_retention_seconds   = each.value.message_retention_seconds
  receive_wait_time_seconds   = each.value.receive_wait_time_seconds

  redrive_policy = each.value.enable_dlq ? jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[each.key].arn
    maxReceiveCount     = each.value.max_receive_count
  }) : null

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-${each.key}"
  })
}
