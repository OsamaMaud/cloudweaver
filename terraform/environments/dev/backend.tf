# Development environment backend configuration

terraform {
  backend "s3" {
    bucket         = "cloudweaver-terraform-state-dev"
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "cloudweaver-terraform-locks-dev"
  }
}
