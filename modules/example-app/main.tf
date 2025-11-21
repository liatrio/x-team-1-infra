# Example Application Module
# This demonstrates a simple ECS service running nginx

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

# Read platform outputs from landing zone
data "terraform_remote_state" "platform" {
  backend = "s3"
  config = {
    bucket = var.platform_state_bucket
    key    = var.platform_state_key
    region = var.platform_state_region
  }
}

locals {
  service_name       = "${var.project_name}-nginx"
  ecs_cluster_name   = data.terraform_remote_state.platform.outputs.ecs_cluster_name
  private_subnet_ids = data.terraform_remote_state.platform.outputs.private_subnet_ids
  vpc_id             = data.terraform_remote_state.platform.outputs.vpc_id
}

# CloudWatch Log Group for ECS logs
resource "aws_cloudwatch_log_group" "nginx" {
  name              = "/ecs/${local.service_name}/${var.environment}"
  retention_in_days = 14

  tags = {
    Name        = "${local.service_name}-logs"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Security Group for ECS service
resource "aws_security_group" "nginx" {
  name        = "${local.service_name}-${var.environment}"
  description = "Security group for ${local.service_name}"
  vpc_id      = local.vpc_id

  ingress {
    description = "HTTP from VPC"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [data.terraform_remote_state.platform.outputs.vpc_cidr_block]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${local.service_name}-sg"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# ECS Task Definition
resource "aws_ecs_task_definition" "nginx" {
  family                   = "${local.service_name}-${var.environment}"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.task.arn

  container_definitions = jsonencode([{
    name      = local.service_name
    image     = "nginx:latest"
    essential = true

    portMappings = [{
      containerPort = 80
      hostPort      = 80
      protocol      = "tcp"
    }]

    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.nginx.name
        awslogs-region        = var.aws_region
        awslogs-stream-prefix = local.service_name
      }
    }

    environment = [{
      name  = "ENVIRONMENT"
      value = var.environment
    }]

    secrets = [{
      name      = "APP_SECRET"
      valueFrom = aws_secretsmanager_secret.app_secret.arn
    }]
  }])

  tags = {
    Name        = "${local.service_name}-taskdef"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# ECS Service
resource "aws_ecs_service" "nginx" {
  name                   = "${local.service_name}-${var.environment}"
  cluster                = local.ecs_cluster_name
  task_definition        = aws_ecs_task_definition.nginx.arn
  desired_count          = var.desired_count
  enable_execute_command = true

  network_configuration {
    subnets          = local.private_subnet_ids
    security_groups  = [aws_security_group.nginx.id]
    assign_public_ip = false
  }

  capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = 1
  }

  capacity_provider_strategy {
    capacity_provider = "FARGATE_SPOT"
    weight            = 1
  }

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  propagate_tags = "SERVICE"

  tags = {
    Name        = "${local.service_name}-service"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
