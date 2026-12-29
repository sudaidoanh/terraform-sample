# AWS Managed CachingOptimized cache policy ID
locals {
  cloudfront_caching_optimized_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6"
}

resource "aws_s3_bucket" "site" {
  for_each = var.sites

  bucket        = try(each.value.bucket_name, "${var.name_prefix}-${each.key}-site")
  force_destroy = try(each.value.force_destroy, false)

  tags = merge(var.tags, {
    Name = try(each.value.bucket_name, "${var.name_prefix}-${each.key}-site")
  })
}

resource "aws_s3_bucket_public_access_block" "site" {
  for_each = aws_s3_bucket.site

  bucket                  = each.value.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "site" {
  for_each = aws_s3_bucket.site

  bucket = each.value.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "site" {
  for_each = aws_s3_bucket.site

  bucket = each.value.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_ownership_controls" "site" {
  for_each = aws_s3_bucket.site

  bucket = each.value.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_cloudfront_origin_access_control" "site" {
  for_each = var.sites

  name                              = "${var.name_prefix}-${each.key}-oac"
  description                       = "OAC for ${var.name_prefix}-${each.key}"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "site" {
  for_each = var.sites

  enabled             = true
  is_ipv6_enabled     = each.value.enable_ipv6
  comment             = "${var.name_prefix}-${each.key}"
  default_root_object = each.value.default_root_object
  aliases             = each.value.aliases
  price_class         = each.value.price_class

  origin {
    domain_name              = aws_s3_bucket.site[each.key].bucket_regional_domain_name
    origin_id                = "s3-${each.key}"
    origin_access_control_id = aws_cloudfront_origin_access_control.site[each.key].id
  }

  default_cache_behavior {
    target_origin_id       = "s3-${each.key}"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    cache_policy_id        = local.cloudfront_caching_optimized_policy_id
  }

  custom_error_response {
    error_code            = 403
    response_code         = 200
    response_page_path    = each.value.error_response_page_path
    error_caching_min_ttl = 0
  }

  custom_error_response {
    error_code            = 404
    response_code         = 200
    response_page_path    = each.value.error_response_page_path
    error_caching_min_ttl = 0
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn            = try(each.value.certificate_arn, null)
    cloudfront_default_certificate = try(each.value.certificate_arn, null) == null
    minimum_protocol_version       = try(each.value.certificate_arn, null) == null ? "TLSv1" : "TLSv1.2_2021"
    ssl_support_method             = try(each.value.certificate_arn, null) == null ? null : "sni-only"
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-${each.key}"
  })
}

data "aws_iam_policy_document" "site" {
  for_each = var.sites

  statement {
    sid     = "AllowCloudFrontServicePrincipalReadOnly"
    actions = ["s3:GetObject"]

    resources = [
      "${aws_s3_bucket.site[each.key].arn}/*"
    ]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.site[each.key].arn]
    }
  }
}

resource "aws_s3_bucket_policy" "site" {
  for_each = var.sites

  bucket = aws_s3_bucket.site[each.key].id
  policy = data.aws_iam_policy_document.site[each.key].json
}
