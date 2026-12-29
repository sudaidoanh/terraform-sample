mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["ap-southeast-1a", "ap-southeast-1b", "ap-southeast-1c"]
    }
  }
}

run "production_security_defaults" {
  command = plan

  variables {
    project              = "acme-platform"
    environment          = "production"
    vpc_cidr             = "10.30.0.0/16"
    public_subnet_cidrs  = ["10.30.1.0/24", "10.30.2.0/24", "10.30.3.0/24"]
    private_subnet_cidrs = ["10.30.11.0/24", "10.30.12.0/24", "10.30.13.0/24"]
    elasticache_enabled  = true
    sqs_queues = {
      jobs = {
        enable_dlq = true
      }
    }
  }

  assert {
    condition     = var.enable_deletion_protection == true
    error_message = "Production must enable deletion protection by default."
  }

  assert {
    condition     = var.enable_waf == true
    error_message = "Production must enable AWS WAFv2 by default."
  }

  assert {
    condition     = var.enable_vpc_flow_logs == true
    error_message = "Production must enable VPC Flow Logs by default."
  }

  assert {
    condition     = var.ecs_enable_execute_command == false
    error_message = "Production must disable ECS Exec by default."
  }

  assert {
    condition     = var.single_nat_gateway == false
    error_message = "Production must use per-AZ NAT Gateways by default."
  }
}
