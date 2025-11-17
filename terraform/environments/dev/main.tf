# Development Environment Configuration

module "aws_dev" {
  source = "../../modules/aws"

  project_name = var.project_name
  environment  = "dev"
  aws_region   = var.aws_region

  # Networking
  vpc_cidr = "10.0.0.0/16"

  # Compute
  instance_type     = "t2.micro"
  desired_capacity  = 1
  min_size          = 1
  max_size          = 2
  enable_monitoring = true

  # Database
  db_instance_class = "db.t3.micro"
  db_engine         = "postgres"
  allocated_storage = 20

  # Tagging
  tags = merge(
    var.common_tags,
    { Environment = "dev" }
  )
}

module "gcp_dev" {
  source = "../../modules/gcp"

  project_name   = var.project_name
  gcp_project_id = var.gcp_project_id
  environment    = "dev"
  gcp_region     = var.gcp_region

  # Networking
  network_name = "${var.project_name}-vpc-dev"
  subnet_cidr  = "10.1.0.0/20"

  # Compute
  machine_type = "e2-micro"
  disk_size_gb = 10

  # Enable monitoring in dev
  enable_monitoring = true
}

module "azure_dev" {
  source = "../../modules/azure"

  project_name = var.project_name
  environment  = "dev"
  azure_region = var.azure_region

  # Networking
  vnet_cidr = "10.2.0.0/16"

  # Compute
  vm_size = "Standard_B1s"

  tags = merge(
    var.common_tags,
    { Environment = "dev" }
  )
}

# Outputs
output "aws_dev_endpoints" {
  description = "AWS dev environment endpoints"
  value = {
    load_balancer_dns = module.aws_dev.load_balancer_dns_name
    database_endpoint = module.aws_dev.database_endpoint
  }
}

output "gcp_dev_endpoints" {
  description = "GCP dev environment endpoints"
  value = {
    cloud_run_url = try(module.gcp_dev.cloud_run_service_url, null)
    database_url  = try(module.gcp_dev.database_connection_name, null)
  }
}

output "azure_dev_endpoints" {
  description = "Azure dev environment endpoints"
  value = {
    app_service_url = module.azure_dev.app_service_default_hostname
    sql_server_fqdn = module.azure_dev.sql_server_fqdn
  }
}
