terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Backend configuration for storing Terraform state
  # State file location: s3://terraform-state-ecs-landingzone-dev/apps/x-team-1/dev/terraform.tfstate
  # Note: Dev environment uses a separate state bucket from prod
  backend "s3" {
    bucket         = "terraform-state-ecs-landingzone-dev"
    key            = "apps/x-team-1/dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
      Team        = "x-team-1"
    }
  }
}

# Example module usage - replace with your actual modules
module "example_app" {
  source = "../../modules/example-app"

  project_name          = var.project_name
  environment           = var.environment
  aws_region            = var.aws_region
  platform_state_bucket = var.platform_state_bucket
  platform_state_key    = var.platform_state_key
  platform_state_region = var.platform_state_region
}
