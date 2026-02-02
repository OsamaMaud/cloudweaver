#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load secret variables from a user-managed file (excluded from source control).
# Create a `.aws-env` (or similar) file that exports the following:
#   AWS_ACCOUNT_ID, AWS_REGION, AWS_DEFAULT_REGION, AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY
# Add `.aws-env` to `.gitignore` to prevent accidental commits.
SECRETS_FILE="${AWS_SECRET_FILE:-${SCRIPT_DIR}/.aws-env}"

if [[ ! -f "$SECRETS_FILE" ]]; then
  cat <<'EOF'
Missing secret file for AWS configuration.
Create a file (e.g. scripts/setup/.aws-env) with the following exports:
  export AWS_ACCOUNT_ID=123456789012
  export AWS_REGION=us-east-1
  export AWS_DEFAULT_REGION=us-east-1
  export AWS_ACCESS_KEY_ID=your-access-key
  export AWS_SECRET_ACCESS_KEY=your-secret-key
Then add the file to `.gitignore` (see scripts/setup/.aws-env in README for guidance).
EOF
  exit 1
fi

# shellcheck source=/dev/null
source "$SECRETS_FILE"

REQUIRED_VARS=(
  AWS_ACCOUNT_ID
  AWS_REGION
  AWS_ACCESS_KEY_ID
  AWS_SECRET_ACCESS_KEY
  TF_IAM_ROLE_NAME
  TF_STATE_BUCKET
)

for var in "${REQUIRED_VARS[@]}"; do
  if [[ -z "${!var:-}" ]]; then
    echo "Missing required variable: $var" >&2
    exit 1
  fi
done

echo "=========================================="
echo "AWS CloudWeaver Configuration"
echo "=========================================="
echo ""

# --- 1. Verify AWS Credentials & Permissions ---
echo "1. Verifying AWS credentials and account access..."
USER_ARN=$(aws sts get-caller-identity --query 'Arn' --output text)
echo "✓ Authenticated as: $USER_ARN"
CURRENT_ACCOUNT=$(aws sts get-caller-identity --query 'Account' --output text)
echo "✓ Current AWS Account: $CURRENT_ACCOUNT"

if [[ "$CURRENT_ACCOUNT" != "$AWS_ACCOUNT_ID" ]]; then
  echo "⚠ WARNING: Current account ($CURRENT_ACCOUNT) does not match AWS_ACCOUNT_ID ($AWS_ACCOUNT_ID)" >&2
fi

# Set default region
export AWS_DEFAULT_REGION="$AWS_REGION"
echo "✓ AWS Region set to: $AWS_REGION"

# --- 2. Create and Configure Terraform IAM Role ---
echo ""
echo "2. Creating and configuring Terraform IAM Role..."

# Create assume role policy document for Terraform
ASSUME_ROLE_POLICY=$(cat <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::${AWS_ACCOUNT_ID}:root"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
)

# Create the IAM role (if it doesn't exist)
if aws iam get-role --role-name "$TF_IAM_ROLE_NAME" &>/dev/null; then
  echo "✓ IAM role '$TF_IAM_ROLE_NAME' already exists"
else
  echo "  Creating IAM role '$TF_IAM_ROLE_NAME'..."
  aws iam create-role \
    --role-name "$TF_IAM_ROLE_NAME" \
    --assume-role-policy-document "$ASSUME_ROLE_POLICY" \
    --description "Role for Terraform to manage CloudWeaver resources" \
    --tags Key=Project,Value=cloudweaver Key=ManagedBy,Value=Terraform
  echo "✓ IAM role created"
fi

# Attach permissions policies to the role
echo "  Attaching permissions policies..."
POLICIES=(
  "arn:aws:iam::aws:policy/AdministratorAccess"
)

for policy in "${POLICIES[@]}"; do
  if aws iam list-attached-role-policies --role-name "$TF_IAM_ROLE_NAME" | grep -q "$(basename "$policy")"; then
    echo "  ✓ Policy $policy already attached"
  else
    aws iam attach-role-policy \
      --role-name "$TF_IAM_ROLE_NAME" \
      --policy-arn "$policy"
    echo "  ✓ Policy $policy attached"
  fi
done

# --- 3. Create S3 Bucket for Terraform State Backend ---
echo ""
echo "3. Creating S3 bucket for Terraform state backend..."

BUCKET_REGION="${AWS_REGION}"
STATE_BUCKET="${TF_STATE_BUCKET}"

if aws s3 ls "s3://${STATE_BUCKET}" &>/dev/null; then
  echo "✓ S3 bucket 's3://${STATE_BUCKET}' already exists"
else
  echo "  Creating S3 bucket 's3://${STATE_BUCKET}'..."
  if [[ "$BUCKET_REGION" == "us-east-1" ]]; then
    # us-east-1 doesn't require LocationConstraint
    aws s3api create-bucket \
      --bucket "$STATE_BUCKET" \
      --region "$BUCKET_REGION"
  else
    aws s3api create-bucket \
      --bucket "$STATE_BUCKET" \
      --region "$BUCKET_REGION" \
      --create-bucket-configuration LocationConstraint="$BUCKET_REGION"
  fi
  echo "✓ S3 bucket created"
fi

# Enable versioning on the bucket
echo "  Enabling versioning on S3 bucket..."
aws s3api put-bucket-versioning \
  --bucket "$STATE_BUCKET" \
  --versioning-configuration Status=Enabled
echo "✓ Versioning enabled"

# Block public access to the bucket
echo "  Blocking public access to S3 bucket..."
aws s3api put-public-access-block \
  --bucket "$STATE_BUCKET" \
  --public-access-block-configuration \
    "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
echo "✓ Public access blocked"

# Enable server-side encryption
echo "  Enabling encryption on S3 bucket..."
aws s3api put-bucket-encryption \
  --bucket "$STATE_BUCKET" \
  --server-side-encryption-configuration '{
    "Rules": [
      {
        "ApplyServerSideEncryptionByDefault": {
          "SSEAlgorithm": "AES256"
        }
      }
    ]
  }'
echo "✓ Encryption enabled"

# --- 4. Create DynamoDB Table for State Locking ---
echo ""
echo "4. Creating DynamoDB table for Terraform state locking..."

LOCK_TABLE="${STATE_BUCKET}-lock"

if aws dynamodb describe-table --table-name "$LOCK_TABLE" &>/dev/null; then
  echo "✓ DynamoDB table '$LOCK_TABLE' already exists"
else
  echo "  Creating DynamoDB table '$LOCK_TABLE'..."
  aws dynamodb create-table \
    --table-name "$LOCK_TABLE" \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region "$AWS_REGION" \
    --tags Key=Project,Value=cloudweaver Key=ManagedBy,Value=Terraform
  
  # Wait for table to be created
  echo "  Waiting for table to be active..."
  aws dynamodb wait table-exists \
    --table-name "$LOCK_TABLE" \
    --region "$AWS_REGION"
  echo "✓ DynamoDB table created and active"
fi

# --- 5. Configure AWS CLI Profile (Optional) ---
echo ""
echo "5. AWS CLI configuration..."

if aws configure list --profile cloudweaver &>/dev/null; then
  echo "✓ AWS profile 'cloudweaver' already exists"
else
  echo "  Creating AWS profile 'cloudweaver'..."
  aws configure set --profile cloudweaver region "$AWS_REGION"
  aws configure set --profile cloudweaver output json
  echo "✓ AWS profile created"
fi

# --- 6. Display Summary and Export Variables ---
echo ""
echo "=========================================="
echo "✓ Configuration Complete"
echo "=========================================="
echo ""
echo "Terraform Backend Configuration:"
echo "  S3 Bucket:     s3://${STATE_BUCKET}"
echo "  DynamoDB Lock: ${LOCK_TABLE}"
echo "  Region:        ${AWS_REGION}"
echo ""
echo "Add the following to terraform/backend.tf:"
cat <<EOF
terraform {
  backend "s3" {
    bucket         = "${STATE_BUCKET}"
    key            = "terraform/state"
    region         = "${AWS_REGION}"
    dynamodb_table = "${LOCK_TABLE}"
    encrypt        = true
  }
}
EOF

echo ""
echo "Environment variables set:"
echo "  AWS_DEFAULT_REGION=${AWS_REGION}"
echo "  AWS_ACCOUNT_ID=${AWS_ACCOUNT_ID}"
echo ""
echo "Terraform is ready to use AWS resources."
echo "Use 'aws sts assume-role' to switch to the Terraform role if needed:"
echo "  aws sts assume-role --role-arn arn:aws:iam::${AWS_ACCOUNT_ID}:role/${TF_IAM_ROLE_NAME} --role-session-name terraform-session"
echo ""
