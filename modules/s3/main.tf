locals {
  buckets = length(var.buckets) > 0 ? var.buckets : {
    artifacts = {
      purpose = "application-artifacts"
    }
  }
}

resource "aws_s3_bucket" "this" {
  for_each = local.buckets

  bucket        = coalesce(try(each.value.name, null), "${var.name_prefix}-${each.key}")
  force_destroy = coalesce(try(each.value.force_destroy, null), var.force_destroy)

  tags = merge(var.tags, {
    Name    = coalesce(try(each.value.name, null), "${var.name_prefix}-${each.key}")
    Purpose = coalesce(try(each.value.purpose, null), each.key)
  })
}

resource "aws_s3_bucket_public_access_block" "this" {
  for_each = var.block_public_access ? aws_s3_bucket.this : {}

  bucket                  = each.value.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "this" {
  for_each = var.enable_versioning ? aws_s3_bucket.this : {}

  bucket = each.value.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  for_each = var.enable_encryption ? aws_s3_bucket.this : {}

  bucket = each.value.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_ownership_controls" "this" {
  for_each = aws_s3_bucket.this

  bucket = each.value.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}
