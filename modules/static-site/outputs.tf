output "bucket_names" {
  value       = { for key, bucket in aws_s3_bucket.site : key => bucket.bucket }
  description = "Frontend bucket names."
}

output "distribution_ids" {
  value       = { for key, distribution in aws_cloudfront_distribution.site : key => distribution.id }
  description = "CloudFront distribution IDs."
}

output "distribution_domain_names" {
  value       = { for key, distribution in aws_cloudfront_distribution.site : key => distribution.domain_name }
  description = "CloudFront distribution domain names."
}

output "distribution_hosted_zone_ids" {
  value       = { for key, distribution in aws_cloudfront_distribution.site : key => distribution.hosted_zone_id }
  description = "CloudFront distribution hosted zone IDs."
}
