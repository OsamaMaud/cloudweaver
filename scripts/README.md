# Automation Scripts

Bash and Python scripts for infrastructure automation, deployment, and maintenance.

## Directory Structure

### `setup/`
Initial environment setup and configuration:
- `install-prerequisites.sh` — Install Terraform, CLI tools, dependencies
- `configure-aws.sh` — AWS credential and profile setup
- `configure-gcp.sh` — GCP authentication setup
- `configure-azure.sh` — Azure login and configuration
- `bootstrap-terraform.sh` — Initialize Terraform state

#### GCP configuration expectations

- `configure-gcp.sh` loads a user-managed `scripts/setup/.gcp-env` (ignored via `.gitignore`) that exports `GCLOUD_PROJECT`, `GCLOUD_REGION`, `GCLOUD_ZONE`.
- The secrets file should be kept out of version control and referenced in `.gitignore`; the script emits a Terraform env loader `scripts/env/.terraform-gcp.env` so Terraform workflows can consume the same values without leaking credentials.

### `deploy/`
Deployment automation:
- `deploy-aws.sh` — Deploy AWS infrastructure
- `deploy-gcp.sh` — Deploy GCP infrastructure
- `deploy-azure.sh` — Deploy Azure infrastructure
- `deploy-all.sh` — Deploy all clouds in sequence
- `rollback.sh` — Rollback to previous state

### `maintenance/`
Infrastructure maintenance tasks:
- `backup.sh` — Backup databases and state
- `restore.sh` — Restore from backups
- `cleanup.sh` — Remove old/unused resources
- `rotate-secrets.sh` — Rotate access credentials
- `update-certificates.sh` — Update SSL certificates

### `monitoring/`
Monitoring and health checks:
- `health-check.sh` — Check service health
- `cost-report.sh` — Generate cloud cost reports
- `usage-report.sh` — Free tier usage summary
- `alert-test.sh` — Test alerting mechanisms

### `testing/`
Automated testing:
- `integration-test.sh` — Run integration tests
- `load-test.sh` — Performance/load testing
- `smoke-test.sh` — Basic smoke tests

## Usage

```bash
# Run setup scripts
./scripts/setup/install-prerequisites.sh
./scripts/setup/configure-aws.sh

# Deploy infrastructure
./scripts/deploy/deploy-all.sh

# Check health
./scripts/monitoring/health-check.sh

# Generate reports
./scripts/monitoring/cost-report.sh
```

## Best Practices

1. Always test scripts in development environment first
2. Use `-x` flag to debug: `bash -x script.sh`
3. Add logging to track automation execution
4. Document any manual steps required
5. Maintain script version compatibility
