# Terraform Modules

This directory contains reusable Terraform modules for your team's infrastructure.

## Current Modules

### example-app
A placeholder module demonstrating proper module structure. Replace this with your actual infrastructure modules.

## Creating New Modules

Each module should be self-contained and focused on a single infrastructure component:

```
modules/
├── example-app/          # Example module (replace with your own)
│   ├── main.tf          # Main resources
│   ├── variables.tf     # Input variables
│   ├── outputs.tf       # Output values
│   └── README.md        # Module documentation
├── networking/          # Example: VPC and networking
├── database/            # Example: RDS or DocumentDB
└── compute/             # Example: ECS services
```

## Module Best Practices

1. **Single Responsibility**: Each module should manage one logical component
2. **Clear Interface**: Well-defined variables and outputs
3. **Documentation**: README explaining purpose, usage, and examples
4. **Tagging**: Include Project, Environment, and ManagedBy tags
5. **Remote State**: Use `data.terraform_remote_state` to read platform outputs

## Example Module Usage

```hcl
module "my_app" {
  source = "../../modules/example-app"

  project_name          = var.project_name
  environment           = var.environment
  aws_region            = var.aws_region
  platform_state_bucket = var.platform_state_bucket
  platform_state_key    = var.platform_state_key
  platform_state_region = var.platform_state_region
}
```

## Getting Started

1. Review the `example-app` module to understand the structure
2. Create a new directory for your module
3. Add `main.tf`, `variables.tf`, `outputs.tf`, and `README.md`
4. Call your module from `envs/dev/main.tf` or `envs/prod/main.tf`
5. Configure module-specific variables in `terraform.tfvars`

## Resources

- [Terraform Module Documentation](https://www.terraform.io/docs/language/modules/index.html)
- [Module Best Practices](https://www.terraform.io/docs/language/modules/develop/index.html)
- [AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
