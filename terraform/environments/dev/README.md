# Development Environment

Configuration and state management for the development environment.

## Files

- `main.tf` — Development infrastructure entry point
- `terraform.tfvars` — Development-specific variable values (not in version control)
- `backend.tf` — Remote state configuration
- `terraform.tfvars.example` — Template for required variables

## Usage

```bash
cd terraform/environments/dev
terraform init
terraform plan
terraform apply
```

## Notes

- Uses smaller instance types for cost optimization
- Shorter retention periods for logs and backups
- Non-redundant configurations for cost efficiency
