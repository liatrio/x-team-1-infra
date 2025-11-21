variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, prod, etc.)"
  type        = string
}

variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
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

# ECS Service Configuration
variable "cpu" {
  description = "CPU units for the ECS task (256 = 0.25 vCPU)"
  type        = number
  default     = 256
}

variable "memory" {
  description = "Memory for the ECS task in MB"
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Desired number of ECS tasks"
  type        = number
  default     = 1
}
