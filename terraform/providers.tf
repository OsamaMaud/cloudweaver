provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
      CreatedAt   = timestamp()
    }
  }
}

provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region

  user_project_override = true
}

provider "azurerm" {
  features {}

  subscription_id = var.azure_subscription_id

  skip_provider_registration = false
}
