locals {
  default_database_ports = {
    postgres = 5432
    mysql    = 3306
    mariadb  = 3306
  }
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.name_prefix}-db-subnets"
  subnet_ids = var.private_subnet_ids

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-db-subnets"
  })
}

resource "aws_security_group" "database" {
  name        = "${var.name_prefix}-db-sg"
  description = "Database access for ${var.name_prefix}"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = length(var.allowed_security_group_ids) > 0 ? var.databases : {}
    content {
      description     = "Database traffic for ${ingress.key}"
      from_port       = try(ingress.value.port, lookup(local.default_database_ports, try(ingress.value.engine, "postgres"), 5432))
      to_port         = try(ingress.value.port, lookup(local.default_database_ports, try(ingress.value.engine, "postgres"), 5432))
      protocol        = "tcp"
      security_groups = var.allowed_security_group_ids
    }
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-db-sg"
  })
}

resource "aws_db_instance" "this" {
  for_each = var.databases

  identifier = "${var.name_prefix}-${each.key}"

  engine         = each.value.engine
  engine_version = each.value.engine_version
  instance_class = each.value.instance_class

  allocated_storage     = each.value.allocated_storage
  max_allocated_storage = each.value.max_allocated_storage
  storage_encrypted     = each.value.storage_encrypted

  db_name  = try(each.value.database_name, replace(each.key, "-", "_"))
  username = each.value.username
  port     = try(each.value.port, lookup(local.default_database_ports, each.value.engine, 5432))

  manage_master_user_password = each.value.manage_master_user_password

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.database.id]

  multi_az                        = each.value.multi_az
  backup_retention_period         = each.value.backup_retention_period
  deletion_protection             = each.value.deletion_protection
  skip_final_snapshot             = each.value.skip_final_snapshot
  final_snapshot_identifier       = each.value.skip_final_snapshot ? null : "${var.name_prefix}-${each.key}-final"
  publicly_accessible             = each.value.publicly_accessible
  performance_insights_enabled    = each.value.performance_insights_enabled
  parameter_group_name            = try(each.value.parameter_group_name, null)
  enabled_cloudwatch_logs_exports = each.value.enabled_cloudwatch_logs_exports
  apply_immediately               = false
  auto_minor_version_upgrade      = true
  copy_tags_to_snapshot           = true

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-${each.key}"
  })
}
