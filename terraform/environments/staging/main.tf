# Staging environment configuration

module "aws_staging" {
  source = "../../modules/aws"

  project_name = var.project_name
  environment  = "staging"
  aws_region   = var.aws_region

  vpc_cidr          = "10.10.0.0/16"
  instance_type     = "t2.small"
  desired_capacity  = 2
  min_size          = 2
  max_size          = 4
  enable_monitoring = true

  db_instance_class = "db.t3.small"
  db_engine         = "postgres"
  allocated_storage = 50
  multi_az          = true

  tags = merge(
    var.common_tags,
    { Environment = "staging" }
  )
}

module "gcp_staging" {
  source = "../../modules/gcp"

  project_name   = var.project_name
  gcp_project_id = var.gcp_project_id
  environment    = "staging"
  gcp_region     = var.gcp_region

  network_name = "${var.project_name}-vpc-staging"
  subnet_cidr  = "10.11.0.0/20"
  machine_type = "e2-small"
  disk_size_gb = 30
  enable_monitoring = true
}

module "azure_staging" {
  source = "../../modules/azure"

  project_name = var.project_name
  environment  = "staging"
  azure_region = var.azure_region

  vnet_cidr = "10.12.0.0/16"
  vm_size   = "Standard_B2s"

  tags = merge(
    var.common_tags,
    { Environment = "staging" }
  )
}
