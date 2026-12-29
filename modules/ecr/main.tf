resource "aws_ecr_repository" "this" {
  for_each = var.repositories

  name                 = coalesce(try(each.value.name, null), "${var.name_prefix}/${each.key}")
  image_tag_mutability = each.value.image_tag_mutability
  force_delete         = each.value.force_delete

  image_scanning_configuration {
    scan_on_push = each.value.scan_on_push
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = merge(var.tags, {
    Name = coalesce(try(each.value.name, null), "${var.name_prefix}/${each.key}")
  })
}

resource "aws_ecr_lifecycle_policy" "this" {
  for_each = var.repositories

  repository = aws_ecr_repository.this[each.key].name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last ${try(each.value.lifecycle_policy.max_image_count, 30)} images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = try(each.value.lifecycle_policy.max_image_count, 30)
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}
