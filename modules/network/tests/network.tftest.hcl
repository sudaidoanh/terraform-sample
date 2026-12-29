mock_provider "aws" {}

run "valid_ha_network_plan" {
  command = plan

  variables {
    name_prefix          = "test-prod"
    vpc_cidr             = "10.30.0.0/16"
    availability_zones   = ["ap-southeast-1a", "ap-southeast-1b"]
    public_subnet_cidrs  = ["10.30.1.0/24", "10.30.2.0/24"]
    private_subnet_cidrs = ["10.30.11.0/24", "10.30.12.0/24"]
    enable_nat_gateway   = true
    single_nat_gateway   = false
    enable_s3_endpoint   = true
    enable_flow_logs     = true
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 2
    error_message = "Expected one NAT Gateway per AZ when single_nat_gateway is false."
  }

  assert {
    condition     = aws_subnet.public["0"].map_public_ip_on_launch == false
    error_message = "Public subnets must not auto-assign public IPs by default."
  }

  assert {
    condition     = length(aws_vpc_endpoint.s3) == 1
    error_message = "Expected S3 Gateway endpoint when enable_s3_endpoint is true."
  }

  assert {
    condition     = length(aws_flow_log.this) == 1
    error_message = "Expected VPC Flow Logs to be provisioned when enable_flow_logs is true."
  }
}

run "rejects_invalid_vpc_cidr" {
  command = plan

  variables {
    name_prefix          = "test-bad"
    vpc_cidr             = "not-a-cidr"
    availability_zones   = ["ap-southeast-1a", "ap-southeast-1b"]
    public_subnet_cidrs  = ["10.30.1.0/24", "10.30.2.0/24"]
    private_subnet_cidrs = ["10.30.11.0/24", "10.30.12.0/24"]
  }

  expect_failures = [
    var.vpc_cidr,
  ]
}
