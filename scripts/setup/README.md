# AWS Configuration Setup Guide

## Overview

This guide walks through setting up AWS for CloudWeaver Terraform provisioning. The `configure-aws.sh` script automates the setup of IAM roles, S3 state backend, and DynamoDB state locking.

## Prerequisites

Before running the configuration script, ensure you have:

1. **AWS Account** with administrative access
2. **AWS CLI** installed and configured with credentials
   ```bash
   brew install awscli
   aws --version
   ```
3. **Terraform** installed
   ```bash
   brew install terraform
   terraform version
   ```
4. **Bash 4+** with `set -euo pipefail` support

### Verify AWS Access

```bash
# Test your AWS credentials
aws sts get-caller-identity

# Expected output:
# {
#     "UserId": "AIDXXXXXXXXXXXXXXXXX",
#     "Account": "123456789012",
#     "Arn": "arn:aws:iam::123456789012:user/your-username"
# }
```

## Setup Steps

### 1. Create AWS Environment File

Create `scripts/setup/.aws-env` with your AWS credentials:

```bash
cd scripts/setup
cp .aws-env.template .aws-env  # (if template exists)
# OR manually create:
cat > .aws-env <<'EOF'
export AWS_ACCOUNT_ID="123456789012"
export AWS_REGION="us-east-1"
export AWS_DEFAULT_REGION="us-east-1"
export AWS_ACCESS_KEY_ID="your-access-key-id"
export AWS_SECRET_ACCESS_KEY="your-secret-access-key"
export TF_IAM_ROLE_NAME="cloudweaver-terraform-role"
export TF_STATE_BUCKET="123456789012-cloudweaver-tf-state"
EOF
```

> ⚠️ **IMPORTANT**: Never commit `.aws-env` to version control. It's already in `.gitignore`.

### 2. Source the Environment File

```bash
# In scripts/setup directory
source .aws-env

# Verify variables are loaded
echo $AWS_ACCOUNT_ID
echo $AWS_REGION
```

### 3. Run the Configuration Script

```bash
# From project root
bash scripts/setup/configure-aws.sh

# OR make it executable first
chmod +x scripts/setup/configure-aws.sh
./scripts/setup/configure-aws.sh
```

### 4. What the Script Does

The script automatically:

✅ **Verifies AWS Credentials**
   - Checks that you're authenticated with correct AWS account
   - Validates access to the AWS account

✅ **Creates IAM Role for Terraform**
   - Creates `cloudweaver-terraform-role` IAM role
   - Attaches `AdministratorAccess` policy (or adjust to least-privilege as needed)
   - Sets up assume role policy

✅ **Creates S3 Backend Bucket**
   - Creates S3 bucket for storing Terraform state
   - Enables versioning for state recovery
   - Blocks public access for security
   - Enables encryption at rest (AES256)

✅ **Creates DynamoDB Lock Table**
   - Creates DynamoDB table for state locking
   - Prevents concurrent Terraform operations
   - Uses `LockID` as partition key

✅ **Configures AWS CLI Profile** (optional)
   - Creates `cloudweaver` AWS profile

### 5. Configure Terraform Backend

After the script completes, update your Terraform backend configuration:

**Option A: Using Environment Variables**

```bash
# Set Terraform variables
export TF_VAR_aws_region="us-east-1"

# Run Terraform
terraform init
terraform plan
```

**Option B: Using Backend Configuration File**

Create or update `terraform/environments/dev/backend.tf`:

```hcl
terraform {
  backend "s3" {
    bucket         = "123456789012-cloudweaver-tf-state"
    key            = "terraform/dev/state"
    region         = "us-east-1"
    dynamodb_table = "123456789012-cloudweaver-tf-state-lock"
    encrypt        = true
  }
}
```

**Option C: Using Backend Config File**

Create `backend-config.hcl`:

```hcl
bucket         = "123456789012-cloudweaver-tf-state"
key            = "terraform/dev/state"
region         = "us-east-1"
dynamodb_table = "123456789012-cloudweaver-tf-state-lock"
encrypt        = true
```

Then initialize:

```bash
terraform init -backend-config=backend-config.hcl
```

## Environment Setup Details

### Environment Variables

| Variable | Purpose | Example |
|----------|---------|---------|
| `AWS_ACCOUNT_ID` | AWS Account identifier | `123456789012` |
| `AWS_REGION` | Default AWS region | `us-east-1` |
| `AWS_DEFAULT_REGION` | AWS CLI default region | `us-east-1` |
| `AWS_ACCESS_KEY_ID` | IAM user access key | Hidden for security |
| `AWS_SECRET_ACCESS_KEY` | IAM user secret key | Hidden for security |
| `TF_IAM_ROLE_NAME` | Terraform IAM role name | `cloudweaver-terraform-role` |
| `TF_STATE_BUCKET` | S3 bucket for state | `123456789012-cloudweaver-tf-state` |

### AWS Resources Created

After running the script, the following resources are created:

**IAM Role:**
- Name: `cloudweaver-terraform-role`
- Trust Policy: Allows root account to assume
- Permissions: AdministratorAccess (or specific policies)

**S3 Bucket:**
- Name: `{AWS_ACCOUNT_ID}-cloudweaver-tf-state`
- Versioning: Enabled
- Public Access: Blocked
- Encryption: AES256

**DynamoDB Table:**
- Name: `{TF_STATE_BUCKET}-lock`
- Partition Key: `LockID` (String)
- Billing: Pay-per-request

## Using the Configuration

### Initialize Terraform

```bash
cd terraform

# Option 1: With environment variables
source ../scripts/setup/.aws-env
terraform init

# Option 2: With backend config
terraform init -backend-config=backend-config.hcl

# Verify backend
terraform init -upgrade
```

### Verify State Backend

```bash
# Check state files
aws s3 ls s3://123456789012-cloudweaver-tf-state/

# Check lock table
aws dynamodb scan --table-name 123456789012-cloudweaver-tf-state-lock
```

## Switching AWS Roles (Optional)

If you want Terraform to assume the `cloudweaver-terraform-role`:

```bash
# Create temporary credentials
AWS_CREDS=$(aws sts assume-role \
  --role-arn arn:aws:iam::123456789012:role/cloudweaver-terraform-role \
  --role-session-name terraform-session \
  --query 'Credentials.[AccessKeyId,SecretAccessKey,SessionToken]' \
  --output text)

# Extract and export
export AWS_ACCESS_KEY_ID=$(echo $AWS_CREDS | awk '{print $1}')
export AWS_SECRET_ACCESS_KEY=$(echo $AWS_CREDS | awk '{print $2}')
export AWS_SESSION_TOKEN=$(echo $AWS_CREDS | awk '{print $3}')

# Now use Terraform
terraform plan
```

## Security Best Practices

✅ **Secrets Management**
- Never commit `.aws-env` (already in `.gitignore`)
- Store credentials in AWS Secrets Manager for production
- Rotate access keys regularly

✅ **IAM Principle of Least Privilege**
- Replace `AdministratorAccess` with specific policy for production
- Example minimal policy:
  ```json
  {
    "Version": "2012-10-17",
    "Statement": [
      {
        "Effect": "Allow",
        "Action": [
          "ec2:*",
          "rds:*",
          "s3:*",
          "iam:*",
          "cloudwatch:*"
        ],
        "Resource": "*"
      }
    ]
  }
  ```

✅ **State Backend Security**
- Bucket versioning: ✅ Enabled
- Public access: ✅ Blocked
- Encryption: ✅ Enabled
- Lock table: ✅ Prevents concurrent applies

✅ **Monitoring**
- Enable CloudTrail for API logging
- Monitor S3 bucket access with CloudWatch
- Set up alerts for unauthorized access attempts

## Troubleshooting

### Issue: "Missing secret file"

**Solution:**
```bash
# Create .aws-env file with required variables
# See section 1 above for template
```

### Issue: "Missing required variable: AWS_ACCOUNT_ID"

**Solution:**
```bash
# Source the .aws-env file
source scripts/setup/.aws-env

# Verify it loaded
echo $AWS_ACCOUNT_ID
```

### Issue: "Unable to locate credentials"

**Solution:**
```bash
# Verify AWS credentials
aws sts get-caller-identity

# Or configure new credentials
aws configure
```

### Issue: "S3 bucket already exists"

**Solution:** 
S3 bucket names are globally unique. Change `TF_STATE_BUCKET` in `.aws-env`:
```bash
export TF_STATE_BUCKET="unique-name-$(date +%s)-tf-state"
```

### Issue: "Access Denied when creating S3 bucket"

**Solution:** 
Ensure your IAM user has these permissions:
```json
{
  "Effect": "Allow",
  "Action": [
    "s3:CreateBucket",
    "s3:PutBucketVersioning",
    "s3:PutPublicAccessBlock",
    "s3:PutEncryption",
    "dynamodb:CreateTable",
    "iam:CreateRole",
    "iam:AttachRolePolicy"
  ],
  "Resource": "*"
}
```

## Next Steps

1. ✅ Configure AWS environment
2. Initialize Terraform with state backend
   ```bash
   terraform init
   ```
3. Review and validate Terraform plan
   ```bash
   terraform plan
   ```
4. Deploy infrastructure
   ```bash
   terraform apply
   ```

## Related Documentation

- [AWS Terraform Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Terraform Remote Backends](https://www.terraform.io/language/settings/backends/configuration)
- [AWS IAM Best Practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [CloudWeaver README](../../README.md)

## Support

For issues or questions:
- Check `docs/guides/troubleshooting.md`
- Review AWS service documentation
- Open an issue on GitHub with details and error logs
