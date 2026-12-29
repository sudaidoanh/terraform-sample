mock_provider "aws" {}

run "creates_encrypted_queue_and_dlq" {
  command = plan

  variables {
    name_prefix = "test-prod"
    queues = {
      jobs = {
        enable_dlq        = true
        max_receive_count = 5
      }
      events = {
        fifo_queue = true
        enable_dlq = true
      }
    }
  }

  assert {
    condition     = aws_sqs_queue.this["jobs"].sqs_managed_sse_enabled == true
    error_message = "SQS queues must enable server-side encryption."
  }

  assert {
    condition     = aws_sqs_queue.this["events"].name == "test-prod-events.fifo"
    error_message = "FIFO queues must append .fifo suffix automatically."
  }

  assert {
    condition     = length(aws_sqs_queue.dlq) == 2
    error_message = "Expected two DLQs to be created."
  }
}
