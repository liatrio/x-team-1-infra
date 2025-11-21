# Example App Module - Nginx ECS Service

This module demonstrates how to deploy a simple ECS service running nginx.

## Module Structure

- **`main.tf`**: ECS service, task definition, security group, CloudWatch logs
- **`iam.tf`**: IAM roles and policies (execution role, task role, ECS Exec permissions)
- **`secrets.tf`**: Secrets Manager secrets and SSM parameters
- **`variables.tf`**: Input variables
- **`outputs.tf`**: Module outputs
- **`README.md`**: This documentation

## What This Module Creates

- **ECS Service**: Fargate service running nginx:latest
- **Task Definition**: Container configuration with 256 CPU / 512 MB memory, secret injection
- **Security Group**: Allows HTTP (port 80) from VPC
- **IAM Roles**: Task execution and task roles with ECS Exec and Secrets Manager permissions
- **CloudWatch Logs**: Log group for container logs with 14-day retention
- **Secrets**: Example application secret stored in AWS Secrets Manager

## Purpose

This example shows:
- ✅ How to read platform outputs from the landing zone (VPC, subnets, ECS cluster)
- ✅ How to create a complete ECS service with all required resources
- ✅ How to structure a Terraform module with proper separation of concerns
- ✅ How to use variables for configurability
- ✅ How to tag resources consistently

## Usage

```hcl
module "example_app" {
  source = "../../modules/example-app"

  project_name          = var.project_name
  environment           = var.environment
  aws_region            = var.aws_region
  platform_state_bucket = var.platform_state_bucket
  platform_state_key    = var.platform_state_key
  platform_state_region = var.platform_state_region
  
  # Optional: Override defaults
  cpu           = 256
  memory        = 512
  desired_count = 1
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| project_name | Project name for resource naming | string | required |
| environment | Environment (dev, prod) | string | required |
| aws_region | AWS region | string | "us-east-1" |
| platform_state_bucket | S3 bucket for platform state | string | required |
| platform_state_key | S3 key for platform state | string | required |
| platform_state_region | AWS region for platform state | string | "us-east-1" |
| cpu | CPU units (256 = 0.25 vCPU) | number | 256 |
| memory | Memory in MB | number | 512 |
| desired_count | Number of tasks to run | number | 1 |

## Outputs

| Name | Description |
|------|-------------|
| service_name | Name of the ECS service |
| service_arn | ARN of the ECS service |
| task_definition_arn | ARN of the task definition |
| security_group_id | ID of the security group |
| log_group_name | Name of the CloudWatch log group |
| app_secret_arn | ARN of the application secret |

## What to Build Here

Replace this example with your actual infrastructure:

### Common Patterns
- **ECS Services**: Container-based applications
- **RDS Databases**: Relational databases (PostgreSQL, MySQL)
- **DocumentDB**: MongoDB-compatible database
- **S3 Buckets**: Object storage
- **Lambda Functions**: Serverless functions
- **API Gateway**: REST/HTTP APIs
- **SQS/SNS**: Message queues and pub/sub
- **ElastiCache**: Redis/Memcached caching

### Best Practices
1. **Use data sources** to read platform outputs (VPC, subnets, security groups)
2. **Tag all resources** with Project, Environment, and ManagedBy
3. **Use variables** for configurable values
4. **Export outputs** for values other modules or environments need
5. **Keep modules focused** - one module per logical component

## Managing Secrets

The `secrets.tf` file demonstrates how to create and inject secrets into your ECS containers.

### Example: Application Secret

The module creates an example secret that's automatically injected into the container:

```hcl
# In secrets.tf
resource "random_password" "app_secret" {
  length  = 32
  special = true
}

resource "aws_secretsmanager_secret" "app_secret" {
  name = "${var.project_name}/${var.environment}/app_secret"
}

# In main.tf (task definition)
secrets = [{
  name      = "APP_SECRET"
  valueFrom = aws_secretsmanager_secret.app_secret.arn
}]
```

The secret is available in the container as the `APP_SECRET` environment variable.

### Adding More Secrets

Uncomment the examples in `secrets.tf` for:
- **SSM Parameter Store**: For configuration values
- **Database passwords**: Auto-generated secure passwords
- **API keys**: External service credentials

### Secrets vs Environment Variables

- **Environment Variables**: Non-sensitive configuration (environment name, region, etc.)
- **Secrets**: Sensitive data (passwords, API keys, tokens)

Secrets are retrieved at container startup and never logged or exposed in task definitions.

## Customizing IAM Permissions

The `iam.tf` file includes example code for adding custom permissions. Uncomment and modify as needed:

```hcl
# Example: Grant S3 access
data "aws_iam_policy_document" "app_permissions" {
  statement {
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]
    resources = ["arn:aws:s3:::my-bucket/*"]
  }
}

resource "aws_iam_policy" "app_permissions" {
  name        = "${local.service_name}-app-${var.environment}"
  description = "Custom permissions for application"
  policy      = data.aws_iam_policy_document.app_permissions.json
}

resource "aws_iam_role_policy_attachment" "task_app_permissions" {
  role       = aws_iam_role.task.name
  policy_arn = aws_iam_policy.app_permissions.arn
}
```

**Common permissions to add:**
- S3 bucket access
- DynamoDB table access
- Secrets Manager secrets
- SQS queue access
- SNS topic publishing

## Adding a Load Balancer (ALB)

This example **does not include an Application Load Balancer** to keep it simple and cost-effective.

### When You Need an ALB

Add an ALB if your service needs:
- ✅ **Public internet access** - Users access your app from the web
- ✅ **HTTPS/SSL termination** - Need to handle SSL certificates
- ✅ **Path-based routing** - Route `/api/*` to one service, `/web/*` to another
- ✅ **Health checks** - Automatic traffic routing away from unhealthy tasks
- ✅ **Multiple target groups** - Blue/green deployments or A/B testing

### When You DON'T Need an ALB

Skip the ALB if your service is:
- ❌ **Background worker** - Processes queues, runs cron jobs
- ❌ **Internal service** - Only accessed by other services in the VPC
- ❌ **API behind API Gateway** - API Gateway handles load balancing
- ❌ **Development/testing** - Save costs in non-prod environments

### Example: sentiment-tracker-infra

For a complete example of ALB configuration with ECS services, see the [sentiment-tracker-infra](https://github.com/liatrio/sentiment-tracker-infra) repository:

- **ALB Configuration**: `modules/app-infrastructure/alb.tf`
- **Target Groups**: Multiple services (API, webapp) attached to single ALB
- **Security Groups**: `modules/app-infrastructure/networking.tf`
- **HTTPS Setup**: Certificate management and listeners
- **Path-based Routing**: Different paths route to different services

This shows a production-ready pattern with multiple services behind a shared ALB.

### Alternative: Platform-Provided Shared ALB

Check with your platform team if they provide a **shared ALB** that multiple teams can use. This:
- Reduces costs (one ALB for many services)
- Centralizes certificate management
- Simplifies team infrastructure

If available, you'd only need to create a target group and attach to the shared ALB.

## Next Steps

1. Review the `example-app` module to understand the structure
2. Replace nginx image with your application image
3. Add custom IAM permissions in `iam.tf` as needed
4. Modify environment variables in the task definition
5. Adjust CPU/memory based on your application needs
6. Add ALB if your service needs public access (see above)
7. Add additional resources (databases, caches, etc.)

## Resources

- [Terraform Module Documentation](https://www.terraform.io/docs/language/modules/index.html)
- [ECS Task IAM Roles](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/task-iam-roles.html)
- [AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [ECS Application Landing Zone](https://github.com/liatrio/ecs-application-landingzone)
