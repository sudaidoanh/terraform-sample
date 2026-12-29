locals {
  name_prefix = "${var.project}-${var.environment}"
}

module "network" {
  source = "../../modules/network"

  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  enable_nat_gateway   = true
  single_nat_gateway   = var.single_nat_gateway
  enable_s3_endpoint   = var.enable_s3_endpoint
  interface_endpoints  = var.vpc_interface_endpoints
  enable_flow_logs     = var.enable_vpc_flow_logs
}

module "security" {
  source = "../../modules/security"

  name_prefix   = local.name_prefix
  vpc_id        = module.network.vpc_id
  ingress_cidrs = var.alb_ingress_cidrs
}

module "alb" {
  source = "../../modules/alb"

  name_prefix                = local.name_prefix
  vpc_id                     = module.network.vpc_id
  public_subnet_ids          = module.network.public_subnet_ids
  security_group_ids         = [module.security.alb_security_group_id]
  certificate_arn            = var.alb_certificate_arn
  health_check_path          = var.alb_health_check_path
  enable_deletion_protection = var.enable_deletion_protection
}

module "waf" {
  count  = var.enable_waf ? 1 : 0
  source = "../../modules/waf"

  name_prefix = local.name_prefix
  scope       = "REGIONAL"
  rate_limit  = var.waf_rate_limit
  resource_arns = {
    alb = module.alb.arn
  }
}

module "dns" {
  count  = var.dns_zone_name != null ? 1 : 0
  source = "../../modules/dns"

  zone_name   = var.dns_zone_name
  create_zone = var.dns_create_zone
  records = {
    for key, rec in var.dns_records : key => merge(rec, {
      alias_dns_name = module.alb.dns_name
      alias_zone_id  = module.alb.zone_id
    })
  }
}

module "ecr" {
  source = "../../modules/ecr"

  name_prefix  = local.name_prefix
  repositories = var.ecr_repositories
}

module "s3" {
  source = "../../modules/s3"

  name_prefix         = local.name_prefix
  buckets             = var.s3_buckets
  force_destroy       = !var.enable_deletion_protection
  enable_versioning   = true
  enable_encryption   = true
  block_public_access = true
}

module "secrets" {
  source = "../../modules/secrets"

  name_prefix = local.name_prefix
  secrets     = var.secrets
}

module "ecs" {
  source = "../../modules/ecs"

  name_prefix                       = local.name_prefix
  vpc_id                            = module.network.vpc_id
  private_subnet_ids                = module.network.private_subnet_ids
  alb_security_group_id             = module.security.alb_security_group_id
  default_target_group_arn          = module.alb.target_group_arn
  enable_execute_command            = var.ecs_enable_execute_command
  enable_deployment_circuit_breaker = true

  services = {
    for name, svc in var.ecs_services : name => {
      image                 = svc.image
      cpu                   = svc.cpu
      memory                = svc.memory
      container_port        = svc.container_port
      desired_count         = svc.desired_count
      assign_public_ip      = svc.assign_public_ip
      environment           = svc.environment
      autoscaling           = svc.autoscaling
      iam_policy_statements = svc.iam_policy_statements
      secrets = {
        for env_var, secret_key in svc.secret_keys : env_var => module.secrets.secret_arns[secret_key]
      }
    }
  }
}

module "rds" {
  count  = length(var.rds_databases) > 0 ? 1 : 0
  source = "../../modules/rds"

  name_prefix                = local.name_prefix
  vpc_id                     = module.network.vpc_id
  private_subnet_ids         = module.network.private_subnet_ids
  allowed_security_group_ids = [module.ecs.security_group_id]
  databases                  = var.rds_databases
}

module "elasticache" {
  count  = var.elasticache_enabled ? 1 : 0
  source = "../../modules/elasticache"

  name_prefix                = local.name_prefix
  vpc_id                     = module.network.vpc_id
  private_subnet_ids         = module.network.private_subnet_ids
  allowed_security_group_ids = [module.ecs.security_group_id]
  node_type                  = var.elasticache_node_type
  num_cache_clusters         = var.elasticache_num_nodes
}

module "sqs" {
  count  = length(var.sqs_queues) > 0 ? 1 : 0
  source = "../../modules/sqs"

  name_prefix = local.name_prefix
  queues      = var.sqs_queues
}

module "static_site" {
  count  = length(var.static_sites) > 0 ? 1 : 0
  source = "../../modules/static-site"

  name_prefix = local.name_prefix
  sites       = var.static_sites
}

module "eks" {
  count  = var.eks_enabled ? 1 : 0
  source = "../../modules/eks"

  name_prefix             = local.name_prefix
  subnet_ids              = module.network.private_subnet_ids
  cluster_version         = var.eks_cluster_version
  endpoint_public_access  = var.environment != "production"
  endpoint_private_access = true
  public_access_cidrs     = var.environment != "production" ? ["0.0.0.0/0"] : []
  node_groups             = var.eks_node_groups
}

module "observability" {
  count  = var.observability_enabled ? 1 : 0
  source = "../../modules/observability"

  name_prefix             = local.name_prefix
  alert_emails            = var.alert_emails
  enable_alb_alarms       = true
  alb_arn_suffix          = module.alb.arn_suffix
  target_group_arn_suffix = module.alb.target_group_arn_suffix
  ecs_cluster_name        = module.ecs.cluster_name
  ecs_services            = module.ecs.service_names
  rds_instances           = try(module.rds[0].database_identifiers, {})
}