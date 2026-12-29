output "bucket_names" {
  value       = { for key, bucket in aws_s3_bucket.this : key => bucket.bucket }
  description = "Created bucket names by logical key."
}

output "bucket_arns" {
  value       = { for key, bucket in aws_s3_bucket.this : key => bucket.arn }
  description = "Created bucket ARNs by logical key."
}
