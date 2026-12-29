terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  type        = string
  description = "AWS region for the minimal ECS API example."
  default     = "ap-southeast-1"
}

locals {
  name_prefix = "demo-ecs-api"
}

module "network" {
  source = "../../modules/network"

  name_prefix          = local.name_prefix
  vpc_cidr             = "10.40.0.0/16"
  public_subnet_cidrs  = ["10.40.1.0/24", "10.40.2.0/24"]
  private_subnet_cidrs = ["10.40.11.0/24", "10.40.12.0/24"]
  single_nat_gateway   = true
  enable_s3_endpoint   = true
}

module "security" {
  source = "../../modules/security"

  name_prefix   = local.name_prefix
  vpc_id        = module.network.vpc_id
  ingress_cidrs = ["0.0.0.0/0"]
}

module "alb" {
  source = "../../modules/alb"

  name_prefix        = local.name_prefix
  vpc_id             = module.network.vpc_id
  public_subnet_ids  = module.network.public_subnet_ids
  security_group_ids = [module.security.alb_security_group_id]
  target_port        = 8080
}

module "ecs" {
  source = "../../modules/ecs"

  name_prefix              = local.name_prefix
  vpc_id                   = module.network.vpc_id
  private_subnet_ids       = module.network.private_subnet_ids
  alb_security_group_id    = module.security.alb_security_group_id
  default_target_group_arn = module.alb.target_group_arn

  services = {
    api = {
      image          = "123456789012.dkr.ecr.ap-southeast-1.amazonaws.com/demo/api:1.0.0"
      cpu            = 256
      memory         = 512
      container_port = 8080
      desired_count  = 2
      autoscaling = {
        enabled      = true
        min_capacity = 2
        max_capacity = 6
      }
    }
  }
}

output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer."
  value       = module.alb.dns_name
}
