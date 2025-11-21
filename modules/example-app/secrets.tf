# Secrets management for the application

locals {
  secret_name_prefix = "${var.project_name}/${var.environment}"
}

# Example: Application secret
# This demonstrates how to create and manage secrets for your application
resource "random_password" "app_secret" {
  length  = 32
  special = true
  upper   = true
  lower   = true
  numeric = true
}

resource "aws_secretsmanager_secret" "app_secret" {
  name        = "${local.secret_name_prefix}/app_secret"
  description = "Example application secret for ${var.project_name}"

  tags = {
    Name        = "${local.service_name}-app-secret"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_secretsmanager_secret_version" "app_secret" {
  secret_id     = aws_secretsmanager_secret.app_secret.id
  secret_string = random_password.app_secret.result
}

# Example: API key stored in SSM Parameter Store
# Uncomment and modify as needed:
#
# resource "aws_ssm_parameter" "api_key" {
#   name        = "/${local.secret_name_prefix}/api_key"
#   description = "API key for external service"
#   type        = "SecureString"
#   value       = var.api_key  # Pass as variable or use random_password
#
#   tags = {
#     Name        = "${local.service_name}-api-key"
#     Project     = var.project_name
#     Environment = var.environment
#     ManagedBy   = "Terraform"
#   }
# }

# Example: Database password
# Uncomment and modify as needed:
#
# resource "random_password" "db_password" {
#   length  = 20
#   special = false  # Some databases don't support special chars
#   upper   = true
#   lower   = true
#   numeric = true
# }
#
# resource "aws_secretsmanager_secret" "db_password" {
#   name        = "${local.secret_name_prefix}/db_password"
#   description = "Database password for ${var.project_name}"
#
#   tags = {
#     Name        = "${local.service_name}-db-password"
#     Project     = var.project_name
#     Environment = var.environment
#     ManagedBy   = "Terraform"
#   }
# }
#
# resource "aws_secretsmanager_secret_version" "db_password" {
#   secret_id     = aws_secretsmanager_secret.db_password.id
#   secret_string = random_password.db_password.result
# }
