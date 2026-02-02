# AWS Setup Quick Reference

## 🚀 5-Minute Quick Start

### 1️⃣ Prepare AWS Credentials
```bash
cd scripts/setup
cat > .aws-env <<EOF
export AWS_ACCOUNT_ID="123456789012"
export AWS_REGION="us-east-1"
export AWS_DEFAULT_REGION="us-east-1"
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export TF_IAM_ROLE_NAME="cloudweaver-terraform-role"
export TF_STATE_BUCKET="123456789012-cloudweaver-tf-state"
EOF
```

### 2️⃣ Run Setup
```bash
source .aws-env
./configure-aws.sh
```

### 3️⃣ Initialize Terraform
```bash
cd terraform
terraform init
terraform plan
terraform apply
```

## 📋 Script Checklist

The `configure-aws.sh` script automatically:

- [ ] Verifies AWS credentials and account access
- [ ] Creates IAM role: `cloudweaver-terraform-role`
- [ ] Creates S3 bucket: `{account-id}-cloudweaver-tf-state`
- [ ] Enables S3 versioning
- [ ] Blocks S3 public access
- [ ] Enables S3 encryption (AES256)
- [ ] Creates DynamoDB lock table
- [ ] Creates AWS CLI profile

## 🔑 Environment Variables Required

| Variable | Example |
|----------|---------|
| `AWS_ACCOUNT_ID` | `123456789012` |
| `AWS_REGION` | `us-east-1` |
| `AWS_DEFAULT_REGION` | `us-east-1` |
| `AWS_ACCESS_KEY_ID` | Your IAM access key |
| `AWS_SECRET_ACCESS_KEY` | Your IAM secret key |
| `TF_IAM_ROLE_NAME` | `cloudweaver-terraform-role` |
| `TF_STATE_BUCKET` | `123456789012-cloudweaver-tf-state` |

## 🔐 Security Reminders

⚠️ **Never commit `.aws-env`** — It's in `.gitignore`

✅ **Use strong credentials** — Create dedicated IAM user for Terraform

✅ **Rotate keys regularly** — Every 90 days recommended

✅ **Enable MFA** — For AWS account root user

✅ **Monitor access** — Enable CloudTrail logging

## 📍 Files Location

```
scripts/setup/
├── configure-aws.sh      ← Main setup script (executable)
├── .aws-env              ← Your AWS credentials (git-ignored)
├── .gcp-env              ← GCP configuration (git-ignored)
├── configure-gcp.sh      ← GCP setup script
└── README.md             ← Full documentation
```

## 🆘 Troubleshooting

**Missing `.aws-env` file?**
```bash
# Create from scratch with your credentials
cat > scripts/setup/.aws-env <<EOF
export AWS_ACCOUNT_ID="YOUR_ID"
export AWS_REGION="us-east-1"
...
EOF
```

**AWS credentials not found?**
```bash
# Verify credentials
aws sts get-caller-identity

# Or configure new ones
aws configure
```

**S3 bucket name taken?**
```bash
# Use a globally unique name
export TF_STATE_BUCKET="my-unique-name-$(date +%s)-tf-state"
```

## 📚 Full Documentation

See `scripts/setup/README.md` for:
- Detailed setup steps
- AWS resources created
- Backend configuration
- Role assumption
- Best practices
- Full troubleshooting guide

## 🎯 After Setup

```bash
# 1. Initialize Terraform with state backend
cd terraform
terraform init

# 2. Validate configuration
terraform validate
terraform fmt -recursive

# 3. Plan infrastructure
terraform plan

# 4. Deploy
terraform apply
```

## ✅ Verify Setup

```bash
# Check S3 bucket exists and has versioning
aws s3 ls | grep cloudweaver-tf-state
aws s3api get-bucket-versioning --bucket YOUR_BUCKET

# Check DynamoDB lock table
aws dynamodb describe-table --table-name YOUR_LOCK_TABLE

# Check IAM role
aws iam get-role --role-name cloudweaver-terraform-role
```

---

For detailed instructions, see [scripts/setup/README.md](README.md)
