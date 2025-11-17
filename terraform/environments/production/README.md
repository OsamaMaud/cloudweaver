# Production Environment

High-availability production infrastructure with redundancy and monitoring.

## Files

- `main.tf` — Production infrastructure entry point
- `terraform.tfvars` — Production-specific variable values (not in version control)
- `backend.tf` — Remote state configuration with locking
- `terraform.tfvars.example` — Template for required variables

## Usage

```bash
cd terraform/environments/production
terraform init
terraform plan
terraform apply
```

## Notes

- Multi-AZ/multi-region configurations for high availability
- Enhanced monitoring and alerting
- Automated backups and disaster recovery
- Requires approval gates for all changes
