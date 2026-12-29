mock_provider "aws" {}

run "ecs_circuit_breaker_and_autoscaling" {
  command = plan

  variables {
    name_prefix           = "test-prod"
    vpc_id                = "vpc-12345678"
    private_subnet_ids    = ["subnet-11111111", "subnet-22222222"]
    alb_security_group_id = "sg-12345678"
    services = {
      api = {
        image          = "123456789012.dkr.ecr.ap-southeast-1.amazonaws.com/app/api:1.0.0"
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

  assert {
    condition     = aws_ecs_service.service["api"].enable_execute_command == false
    error_message = "ECS Exec must be disabled by default."
  }

  assert {
    condition     = aws_ecs_service.service["api"].deployment_circuit_breaker[0].enable == true && aws_ecs_service.service["api"].deployment_circuit_breaker[0].rollback == true
    error_message = "Deployment circuit breaker with rollback must be enabled."
  }

  assert {
    condition     = length(aws_appautoscaling_target.service) == 1
    error_message = "Expected autoscaling target when autoscaling.enabled is true."
  }
}
