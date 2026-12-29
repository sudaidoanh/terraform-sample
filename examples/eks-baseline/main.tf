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
  region = "ap-southeast-1"
}

locals {
  name_prefix = "demo-eks"
}

module "network" {
  source = "../../modules/network"

  name_prefix          = local.name_prefix
  vpc_cidr             = "10.50.0.0/16"
  public_subnet_cidrs  = ["10.50.1.0/24", "10.50.2.0/24"]
  private_subnet_cidrs = ["10.50.11.0/24", "10.50.12.0/24"]
  single_nat_gateway   = true
}

module "eks" {
  source = "../../modules/eks"

  name_prefix             = local.name_prefix
  subnet_ids              = module.network.private_subnet_ids
  cluster_version         = "1.31"
  endpoint_public_access  = false
  endpoint_private_access = true
  public_access_cidrs     = []

  node_groups = {
    system = {
      instance_types = ["t3.medium"]
      capacity_type  = "ON_DEMAND"
      min_size       = 2
      max_size       = 4
      desired_size   = 2
      disk_size      = 50
    }
  }
}

output "cluster_endpoint" {
  description = "Private EKS control-plane API endpoint."
  value       = module.eks.cluster_endpoint
}
