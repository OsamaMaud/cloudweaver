# Terraform Configuration

This directory contains all Terraform Infrastructure-as-Code for CloudWeaver.

## Directory Structure

### `modules/`
Reusable Terraform modules organized by cloud provider:
- **aws/** — Amazon Web Services modules (VPC, EC2, RDS, Lambda, etc.)
- **gcp/** — Google Cloud Platform modules (Compute Engine, Cloud Run, Cloud Functions, etc.)
- **azure/** — Microsoft Azure modules (VMs, App Service, Functions, etc.)
- **shared/** — Cross-cloud modules (VPN mesh, secret sync, monitoring aggregation)

### `environments/`
Environment-specific configurations:
- **dev/** — Development environment
- **staging/** — Staging environment
- **production/** — Production environment

### `tests/`
Terraform validation and testing:
- **unit/** — Module-level tests
- **integration/** — Multi-module integration tests

## Quick Start

```bash
# Initialize Terraform (downloads providers and modules)
terraform init

# Plan infrastructure changes
terraform plan

# Apply approved changes
terraform apply

# Format all files
terraform fmt -recursive

# Validate configuration
terraform validate
```

## Key Files

- `main.tf` — Primary resource definitions
- `variables.tf` — Input variables and defaults
- `outputs.tf` — Output values for downstream use
- `terraform.tfvars.example` — Example variable values
- `versions.tf` — Provider version constraints
- `backend.tf` — Remote state configuration

## State Management

Terraform state is stored remotely to:
- Enable team collaboration
- Prevent concurrent modifications
- Maintain audit trail

State files are **never** committed to version control.

## Secrets Management

Sensitive values (passwords, API keys) are managed via:
- Environment variables
- AWS Secrets Manager / Azure Key Vault / GCP Secret Manager
- GitHub Secrets (for CI/CD)

Never hardcode secrets in `.tf` files.
