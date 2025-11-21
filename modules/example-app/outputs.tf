output "service_name" {
  description = "Name of the ECS service"
  value       = aws_ecs_service.nginx.name
}

output "service_arn" {
  description = "ARN of the ECS service"
  value       = aws_ecs_service.nginx.id
}

output "task_definition_arn" {
  description = "ARN of the ECS task definition"
  value       = aws_ecs_task_definition.nginx.arn
}

output "security_group_id" {
  description = "ID of the security group for the ECS service"
  value       = aws_security_group.nginx.id
}

output "log_group_name" {
  description = "Name of the CloudWatch log group"
  value       = aws_cloudwatch_log_group.nginx.name
}

output "app_secret_arn" {
  description = "ARN of the application secret"
  value       = aws_secretsmanager_secret.app_secret.arn
}
