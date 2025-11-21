# IAM roles and policies for ECS tasks

# Assume role policy for ECS tasks
data "aws_iam_policy_document" "task_assume" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

# Task Role - Runtime permissions for the container
resource "aws_iam_role" "task" {
  name               = "${local.service_name}-task-${var.environment}"
  assume_role_policy = data.aws_iam_policy_document.task_assume.json

  tags = {
    Name        = "${local.service_name}-task-role"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Execution Role - Permissions to start the container
resource "aws_iam_role" "execution" {
  name               = "${local.service_name}-execution-${var.environment}"
  assume_role_policy = data.aws_iam_policy_document.task_assume.json

  tags = {
    Name        = "${local.service_name}-execution-role"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Attach AWS managed policy for ECS task execution
resource "aws_iam_role_policy_attachment" "execution_policy" {
  role       = aws_iam_role.execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Policy to allow ECS Exec (SSM Session Manager)
data "aws_iam_policy_document" "ecs_exec" {
  statement {
    effect = "Allow"
    actions = [
      "ssmmessages:CreateControlChannel",
      "ssmmessages:CreateDataChannel",
      "ssmmessages:OpenControlChannel",
      "ssmmessages:OpenDataChannel"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "ecs_exec" {
  name        = "${local.service_name}-ecs-exec-${var.environment}"
  description = "Allow ECS Exec to connect to containers via SSM"
  policy      = data.aws_iam_policy_document.ecs_exec.json

  tags = {
    Name        = "${local.service_name}-ecs-exec-policy"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_iam_role_policy_attachment" "task_ecs_exec" {
  role       = aws_iam_role.task.name
  policy_arn = aws_iam_policy.ecs_exec.arn
}

resource "aws_iam_role_policy_attachment" "execution_ecs_exec" {
  role       = aws_iam_role.execution.name
  policy_arn = aws_iam_policy.ecs_exec.arn
}

# Policy to allow execution role to retrieve secrets
data "aws_iam_policy_document" "secrets_access" {
  statement {
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue"
    ]
    resources = [
      aws_secretsmanager_secret.app_secret.arn
    ]
  }
}

resource "aws_iam_policy" "secrets_access" {
  name        = "${local.service_name}-secrets-${var.environment}"
  description = "Allow ECS task execution role to retrieve secrets"
  policy      = data.aws_iam_policy_document.secrets_access.json

  tags = {
    Name        = "${local.service_name}-secrets-policy"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_iam_role_policy_attachment" "execution_secrets_access" {
  role       = aws_iam_role.execution.name
  policy_arn = aws_iam_policy.secrets_access.arn
}

# Example: Add custom policies for your application
# Uncomment and modify as needed:
#
# data "aws_iam_policy_document" "app_permissions" {
#   statement {
#     effect = "Allow"
#     actions = [
#       "s3:GetObject",
#       "s3:PutObject"
#     ]
#     resources = ["arn:aws:s3:::my-bucket/*"]
#   }
# }
#
# resource "aws_iam_policy" "app_permissions" {
#   name        = "${local.service_name}-app-${var.environment}"
#   description = "Custom permissions for application"
#   policy      = data.aws_iam_policy_document.app_permissions.json
# }
#
# resource "aws_iam_role_policy_attachment" "task_app_permissions" {
#   role       = aws_iam_role.task.name
#   policy_arn = aws_iam_policy.app_permissions.arn
# }
