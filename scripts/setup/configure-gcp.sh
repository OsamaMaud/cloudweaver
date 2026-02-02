#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load secret variables from a user-managed file (excluded from source control).
# Create a `.gcp-env` (or similar) file that exports the following:
#   GCLOUD_PROJECT, GCLOUD_REGION, GCLOUD_ZONE, GCLOUD_SERVICE_ACCOUNT_KEY_FILE
# Add `.gcp-env` to `.gitignore` to prevent accidental commits.
SECRETS_FILE="${GCP_SECRET_FILE:-${SCRIPT_DIR}/.gcp-env}"

if [[ ! -f "$SECRETS_FILE" ]]; then
  cat <<'EOF'
Missing secret file for GCP configuration.
Create a file (e.g. scripts/setup/.gcp-env) with the following exports:
  export GCLOUD_PROJECT=your-project-id
  export GCLOUD_REGION=us-central1
  export GCLOUD_ZONE=us-central1-a
Then add the file to `.gitignore` (see scripts/setup/.gcp-env in README for guidance).
EOF
  exit 1
fi

# shellcheck source=/dev/null
source "$SECRETS_FILE"

REQUIRED_VARS=(
  GCLOUD_PROJECT
  GCLOUD_REGION
  GCLOUD_ZONE
  SA_EMAIL
  TF_SA_NAME
  TF_STATE_BUCKET
)

for var in "${REQUIRED_VARS[@]}"; do
  if [[ -z "${!var:-}" ]]; then
    echo "Missing required variable: $var" >&2
    exit 1
  fi
done


echo "Setting active project, region, and zone..."
gcloud config set project "$GCLOUD_PROJECT"
gcloud config set compute/region "$GCLOUD_REGION"
gcloud config set compute/zone "$GCLOUD_ZONE"


# Authenticate your local user credentials using Application Default Credentials (ADC)
# **CRITICAL STEP:** This logs you in and stores your token locally.
gcloud auth application-default login

# # Get the email of the currently logged-in user
USER_EMAIL=$(gcloud config get-value account)
echo "Authenticated User Email: $USER_EMAIL"


echo "Enabling required APIs..."
APIS=(
  compute.googleapis.com
  storage.googleapis.com
  iam.googleapis.com
  secretmanager.googleapis.com
  cloudresourcemanager.googleapis.com
)
for api in "${APIS[@]}"; do
  gcloud services enable "$api" --project="$GCLOUD_PROJECT"
done

# --- 2. Create and Configure Terraform Service Account (SA) ---
echo "2. Creating and configuring Terraform Service Account..."

# Create the service account (if it doesn't exist)
gcloud iam service-accounts create "$TF_SA_NAME" \
    --display-name="Terraform Executor SA" \
    --description="SA used by Terraform for provisioning GCP resources via impersonation" \
    --project="$GCLOUD_PROJECT" --quiet

# Grant the SA 'Editor' role (This grants the SA permission to manage resources)
# NOTE: Replace 'roles/editor' with specific, least-privilege roles later!
gcloud projects add-iam-policy-binding "$GCLOUD_PROJECT" \
    --member="serviceAccount:$SA_EMAIL" \
    --role="roles/editor" --quiet

# --- 3. Grant Impersonation Permissions (The Core of the Best Practice) ---
echo "3. Granting your user permission to impersonate the SA..."

# Grant the **USER_EMAIL** the 'Service Account Token Creator' role on the SA.
# This allows your user to generate short-lived credentials for the SA.
gcloud iam service-accounts add-iam-policy-binding "$SA_EMAIL" \
    --member="user:$USER_EMAIL" \
    --role="roles/iam.serviceAccountTokenCreator" --quiet

# Export the impersonation variable for the Terraform provider block
export GOOGLE_IMPERSONATE_SERVICE_ACCOUNT="$SA_EMAIL"
echo ""
echo "🔥 Impersonation Variable Exported:"
echo "export GOOGLE_IMPERSONATE_SERVICE_ACCOUNT=$SA_EMAIL"

# --- 4. Terraform State Backend Setup ---
echo "4. Creating GCS bucket for Terraform state backend..."

# Create a GCS bucket for state management
gsutil mb -p "$GCLOUD_PROJECT" -l "$GCLOUD_REGION" "gs://${TF_STATE_BUCKET}" 2>/dev/null || echo "Bucket gs://${TF_STATE_BUCKET} already exists or failed to create."

# Enable versioning on the bucket
gsutil versioning set on "gs://${TF_STATE_BUCKET}"

echo "--- Configuration Complete ---"
echo "Terraform is ready to run using Service Account Impersonation."
echo "Your Terraform provider block should use: impersonate_service_account = \"$SA_EMAIL\""
