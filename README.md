# x-team-1 Infrastructure Repository

Infrastructure repository for the **x-team-1** team.

## Important Notice

⚠️ **Before deploying infrastructure, ensure the landing zone onboarding PR has been approved and merged.** This grants your team the necessary IAM roles and permissions.

## Overview

This repository contains Terraform configurations for deploying and managing infrastructure for the x-team-1 team on the ECS Application Landing Zone platform.

## Structure

```
.
├── envs/
│   ├── dev/          # Development environment configuration
│   └── prod/         # Production environment configuration
├── modules/          # Reusable Terraform modules
└── .github/
    └── workflows/    # CI/CD workflows for Terraform
```

## Getting Started

### Prerequisites

- Access to the ECS Application Landing Zone
- AWS CLI configured
- Terraform >= 1.0
- Approved landing zone onboarding PR (see Important Notice above)

### Deployment

1. **Verify Landing Zone Access**
   - Confirm your team's PR in [ecs-application-landingzone](https://github.com/liatrio/ecs-application-landingzone) has been merged
   - Verify your team appears in both `envs/dev/terraform.tfvars` and `envs/prod/terraform.tfvars`
   - Your team should have an IAM role: `x-team-1-terraform-role`

2. **Configure GitHub Actions (for CI/CD)**
   
   Set the following repository variables in GitHub Settings → Secrets and variables → Actions → Variables:
   
   - `AWS_ROLE_ARN`: ARN of your team's Terraform role from the landing zone
     - Example: `arn:aws:iam::123456789012:role/x-team-1-terraform-role`
     - Find this in the landing zone outputs after your PR is merged
   - `AWS_REGION`: AWS region (default: `us-east-1`)

3. **Local Development (Optional)**
   
   For local Terraform runs:
   ```bash
   cd envs/dev  # or envs/prod
   
   # Initialize Terraform
   terraform init
   
   # Plan changes
   terraform plan
   
   # Apply changes (requires AWS credentials)
   terraform apply
   ```
   
   Note: You'll need AWS credentials with permissions to assume your team's Terraform role.

4. **CI/CD Deployment (Recommended)**
   
   - Push changes to `main` branch
   - GitHub Actions will automatically plan and apply for dev
   - For prod, create a PR to trigger plan, then merge to apply

## IAM Roles

This repository uses **two types of IAM roles**:

### 1. Team Terraform Role (from Landing Zone)
- **Name:** `x-team-1-terraform-role`
- **Created by:** Landing zone platform team
- **Used by:** GitHub Actions workflows to deploy infrastructure
- **Purpose:** Allows your CI/CD to run `terraform apply`
- **Configured in:** GitHub repository variables (`AWS_ROLE_ARN`)

### 2. ECS Task/Execution Roles (created by your Terraform)
- **Names:** `{service-name}-task-{env}`, `{service-name}-execution-{env}`
- **Created by:** Your Terraform code in `modules/example-app/iam.tf`
- **Used by:** ECS containers at runtime
- **Purpose:** Allows containers to access AWS services (S3, Secrets Manager, etc.)

**Important:** Do NOT confuse these roles. The team Terraform role is for deploying infrastructure, while task/execution roles are for running containers.

## Environments

### Development (dev)
- Allowed branches: `main`, `develop`
- Purpose: Testing and development workloads
- Auto-deploys on push to `main`

### Production (prod)
- Allowed branches: `main` only
- Purpose: Production workloads
- Requires PR review before deployment

## Links

- [ECS Application Landing Zone](https://github.com/liatrio/ecs-application-landingzone)
- [Platform Documentation](https://github.com/liatrio/ecs-application-landingzone/blob/main/README.md)
- [Team Onboarding Guide](https://github.com/liatrio/ecs-application-landingzone/blob/main/TEAM_ONBOARDING.md)

## Support

For questions or issues, please contact the platform team or open an issue in the landing zone repository.
