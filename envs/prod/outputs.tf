output "nginx_service_name" {
  description = "Name of the nginx ECS service"
  value       = module.example_app.service_name
}

output "nginx_service_arn" {
  description = "ARN of the nginx ECS service"
  value       = module.example_app.service_arn
}

output "nginx_log_group" {
  description = "CloudWatch log group for nginx service"
  value       = module.example_app.log_group_name
}

# Add environment-level outputs here
