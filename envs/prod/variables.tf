variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "x-team-1"
}

variable "environment" {
  description = "Environment name (dev, prod, etc.)"
  type        = string
  default     = "prod"
}

variable "platform_state_bucket" {
  description = "S3 bucket for platform Terraform state"
  type        = string
}

variable "platform_state_key" {
  description = "S3 key for platform Terraform state"
  type        = string
}

variable "platform_state_region" {
  description = "AWS region for platform state bucket"
  type        = string
  default     = "us-east-1"
}
