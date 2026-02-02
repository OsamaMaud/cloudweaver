#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load secret variables from a user-managed file (excluded from source control).
# Create a `.azure-env` (or similar) file that exports the following:
#   AZURE_SUBSCRIPTION_ID, AZURE_TENANT_ID, AZURE_LOCATION, AZURE_RESOURCE_GROUP
# Add `.azure-env` to `.gitignore` to prevent accidental commits.
SECRETS_FILE="${AZURE_SECRET_FILE:-${SCRIPT_DIR}/.azure-env}"

if [[ ! -f "$SECRETS_FILE" ]]; then
  cat <<'EOF'
Missing secret file for Azure configuration.
Create a file (e.g. scripts/setup/.azure-env) with the following exports:
  export AZURE_SUBSCRIPTION_ID=00000000-0000-0000-0000-000000000000
  export AZURE_TENANT_ID=00000000-0000-0000-0000-000000000000
  export AZURE_LOCATION=eastus
  export AZURE_RESOURCE_GROUP=cloudweaver-rg
  export TF_SA_NAME=terraform-sa
  export TF_STORAGE_ACCOUNT=tfstatexyz
  export TF_CONTAINER_NAME=terraform-state
Then add the file to `.gitignore` (see scripts/setup/.azure-env in README for guidance).
EOF
  exit 1
fi

# shellcheck source=/dev/null
source "$SECRETS_FILE"

REQUIRED_VARS=(
  AZURE_SUBSCRIPTION_ID
  AZURE_TENANT_ID
  AZURE_LOCATION
  AZURE_RESOURCE_GROUP
  TF_SA_NAME
  TF_STORAGE_ACCOUNT
  TF_CONTAINER_NAME
)

for var in "${REQUIRED_VARS[@]}"; do
  if [[ -z "${!var:-}" ]]; then
    echo "Missing required variable: $var" >&2
    exit 1
  fi
done

echo "=========================================="
echo "Azure CloudWeaver Configuration"
echo "=========================================="
echo ""

# --- 1. Verify Azure Credentials & Permissions ---
echo "1. Verifying Azure credentials and account access..."

# Login to Azure (if not already authenticated)
if ! az account show &>/dev/null; then
  echo "  Logging in to Azure..."
  az login --tenant "$AZURE_TENANT_ID"
fi

# Set active subscription
az account set --subscription "$AZURE_SUBSCRIPTION_ID"
CURRENT_SUBSCRIPTION=$(az account show --query id --output tsv)
echo "✓ Active subscription: $CURRENT_SUBSCRIPTION"

# Get authenticated user info
USER_EMAIL=$(az account show --query user.name --output tsv)
echo "✓ Authenticated as: $USER_EMAIL"

# Verify subscription ID matches
if [[ "$CURRENT_SUBSCRIPTION" != "$AZURE_SUBSCRIPTION_ID" ]]; then
  echo "⚠ WARNING: Current subscription ($CURRENT_SUBSCRIPTION) does not match AZURE_SUBSCRIPTION_ID ($AZURE_SUBSCRIPTION_ID)" >&2
fi

echo "✓ Azure Location set to: $AZURE_LOCATION"

# --- 2. Create Resource Group ---
echo ""
echo "2. Creating or verifying Resource Group..."

if az group exists --name "$AZURE_RESOURCE_GROUP" --query value --output tsv | grep -q "true"; then
  echo "✓ Resource group '$AZURE_RESOURCE_GROUP' already exists"
else
  echo "  Creating resource group '$AZURE_RESOURCE_GROUP'..."
  az group create \
    --name "$AZURE_RESOURCE_GROUP" \
    --location "$AZURE_LOCATION" \
    --tags Project=cloudweaver ManagedBy=Terraform
  echo "✓ Resource group created"
fi

# --- 3. Create Storage Account for Terraform State Backend ---
echo ""
echo "3. Creating Storage Account for Terraform state backend..."

# Storage account names must be globally unique and between 3-24 characters
if az storage account show --name "$TF_STORAGE_ACCOUNT" --resource-group "$AZURE_RESOURCE_GROUP" &>/dev/null; then
  echo "✓ Storage account '$TF_STORAGE_ACCOUNT' already exists"
else
  echo "  Creating storage account '$TF_STORAGE_ACCOUNT'..."
  az storage account create \
    --name "$TF_STORAGE_ACCOUNT" \
    --resource-group "$AZURE_RESOURCE_GROUP" \
    --location "$AZURE_LOCATION" \
    --sku Standard_LRS \
    --kind StorageV2 \
    --https-only true \
    --tags Project=cloudweaver ManagedBy=Terraform
  echo "✓ Storage account created"
fi

# Get storage account key
STORAGE_ACCOUNT_KEY=$(az storage account keys list \
  --resource-group "$AZURE_RESOURCE_GROUP" \
  --account-name "$TF_STORAGE_ACCOUNT" \
  --query '[0].value' \
  --output tsv)

# Export storage account key for Terraform backend
export AZURE_STORAGE_KEY="$STORAGE_ACCOUNT_KEY"
echo "✓ Storage account key retrieved and exported"

# --- 4. Create Blob Container for State Storage ---
echo ""
echo "4. Creating blob container for Terraform state..."

if az storage container exists \
  --account-name "$TF_STORAGE_ACCOUNT" \
  --name "$TF_CONTAINER_NAME" \
  --account-key "$STORAGE_ACCOUNT_KEY" \
  --query exists --output tsv | grep -q "true"; then
  echo "✓ Blob container '$TF_CONTAINER_NAME' already exists"
else
  echo "  Creating blob container '$TF_CONTAINER_NAME'..."
  az storage container create \
    --account-name "$TF_STORAGE_ACCOUNT" \
    --name "$TF_CONTAINER_NAME" \
    --account-key "$STORAGE_ACCOUNT_KEY"
  echo "✓ Blob container created"
fi

# --- 5. Create Service Principal for Terraform ---
echo ""
echo "5. Creating or verifying Service Principal for Terraform..."

# Check if service principal already exists
SP_ID=$(az ad sp list --display-name "$TF_SA_NAME" --query '[0].id' --output tsv 2>/dev/null || echo "")

if [[ -n "$SP_ID" && "$SP_ID" != "None" ]]; then
  echo "✓ Service Principal '$TF_SA_NAME' already exists"
  SP_CLIENT_ID=$(az ad sp show --id "$SP_ID" --query appId --output tsv)
else
  echo "  Creating Service Principal '$TF_SA_NAME'..."
  SP_OUTPUT=$(az ad sp create-for-rbac \
    --name "$TF_SA_NAME" \
    --role Contributor \
    --scopes "/subscriptions/$AZURE_SUBSCRIPTION_ID")
  
  SP_CLIENT_ID=$(echo "$SP_OUTPUT" | jq -r '.appId')
  SP_CLIENT_SECRET=$(echo "$SP_OUTPUT" | jq -r '.password')
  SP_ID=$(echo "$SP_OUTPUT" | jq -r '.id')
  
  echo "✓ Service Principal created"
  echo ""
  echo "⚠️  IMPORTANT: Save these credentials securely (will not be shown again):"
  echo "  Client ID:     $SP_CLIENT_ID"
  echo "  Client Secret: $SP_CLIENT_SECRET"
  echo "  Tenant ID:     $AZURE_TENANT_ID"
  echo ""
fi

# Export service principal environment variables for Terraform
export AZURE_CLIENT_ID="$SP_CLIENT_ID"
echo "✓ Service Principal environment variables exported"

# --- 6. Grant Storage Permissions to Service Principal ---
echo ""
echo "6. Granting Storage permissions to Service Principal..."

# Grant 'Storage Blob Data Contributor' role
az role assignment create \
  --assignee "$SP_CLIENT_ID" \
  --role "Storage Blob Data Contributor" \
  --scope "/subscriptions/$AZURE_SUBSCRIPTION_ID/resourceGroups/$AZURE_RESOURCE_GROUP/providers/Microsoft.Storage/storageAccounts/$TF_STORAGE_ACCOUNT" \
  2>/dev/null || echo "✓ Storage permissions already assigned or role assignment exists"

echo "✓ Storage permissions configured"

# --- 7. Display Summary and Backend Configuration ---
echo ""
echo "=========================================="
echo "✓ Configuration Complete"
echo "=========================================="
echo ""
echo "Terraform Backend Configuration:"
echo "  Storage Account: $TF_STORAGE_ACCOUNT"
echo "  Container Name:  $TF_CONTAINER_NAME"
echo "  Resource Group:  $AZURE_RESOURCE_GROUP"
echo "  Location:        $AZURE_LOCATION"
echo ""
echo "Add the following to terraform/backend.tf:"
cat <<EOF
terraform {
  backend "azurerm" {
    resource_group_name  = "$AZURE_RESOURCE_GROUP"
    storage_account_name = "$TF_STORAGE_ACCOUNT"
    container_name       = "$TF_CONTAINER_NAME"
    key                  = "terraform.tfstate"
  }
}
EOF

echo ""
echo "Environment variables set:"
echo "  AZURE_SUBSCRIPTION_ID=$AZURE_SUBSCRIPTION_ID"
echo "  AZURE_TENANT_ID=$AZURE_TENANT_ID"
echo "  AZURE_LOCATION=$AZURE_LOCATION"
echo "  AZURE_CLIENT_ID=$SP_CLIENT_ID"
echo "  AZURE_STORAGE_KEY=<set>"
echo ""
echo "Service Principal Info:"
echo "  Name:      $TF_SA_NAME"
echo "  Client ID: $SP_CLIENT_ID"
echo ""
echo "Terraform is ready to use Azure resources."
echo "Ensure the following variables are set in your Terraform provider block:"
echo "  subscription_id = var.azure_subscription_id"
echo "  tenant_id       = var.azure_tenant_id"
echo "  client_id       = var.azure_client_id"
echo "  client_secret   = var.azure_client_secret  (from service principal)"
echo ""
