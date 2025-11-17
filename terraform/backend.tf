terraform {
  backend "s3" {
    bucket         = "cloudweaver-terraform-state"
    key            = "terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }

  # Uncomment for local development
  # backend "local" {
  #   path = ".terraform/local.tfstate"
  # }

  # Uncomment for Terraform Cloud
  # cloud {
  #   organization = "your-org"
  #   workspaces {
  #     name = "cloudweaver"
  #   }
  # }
}
