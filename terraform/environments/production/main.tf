# Production environment configuration

module "aws_prod" {
  source = "../../modules/aws"

  project_name = var.project_name
  environment  = "production"
  aws_region   = var.aws_region

  vpc_cidr          = "10.20.0.0/16"
  instance_type     = "t2.medium"
  desired_capacity  = 3
  min_size          = 3
  max_size          = 10
  enable_monitoring = true
  enable_logging    = true

  db_instance_class = "db.t3.medium"
  db_engine         = "postgres"
  allocated_storage = 100
  multi_az          = true
  backup_retention_period = 30

  tags = merge(
    var.common_tags,
    { Environment = "production" }
  )
}

module "gcp_prod" {
  source = "../../modules/gcp"

  project_name   = var.project_name
  gcp_project_id = var.gcp_project_id
  environment    = "production"
  gcp_region     = var.gcp_region

  network_name = "${var.project_name}-vpc-prod"
  subnet_cidr  = "10.21.0.0/20"
  machine_type = "e2-standard-2"
  disk_size_gb = 50
  enable_monitoring = true
  enable_logging    = true
}

module "azure_prod" {
  source = "../../modules/azure"

  project_name = var.project_name
  environment  = "production"
  azure_region = var.azure_region

  vnet_cidr = "10.22.0.0/16"
  vm_size   = "Standard_D2s_v3"

  tags = merge(
    var.common_tags,
    { Environment = "production" }
  )
}
