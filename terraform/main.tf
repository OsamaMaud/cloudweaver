# Root module - orchestrates all cloud provider modules

# AWS Infrastructure
# module "aws_networking" {
#   source = "./modules/aws/networking"
#
#   environment = var.environment
#   aws_region  = var.aws_region
#   project_name = var.project_name
#
#   tags = var.tags
# }

# module "aws_compute" {
#   source = "./modules/aws/compute"
#
#   depends_on = [module.aws_networking]
#
#   environment = var.environment
#   project_name = var.project_name
#
#   tags = var.tags
# }

# GCP Infrastructure
# module "gcp_networking" {
#   source = "./modules/gcp/networking"
#
#   environment = var.environment
#   gcp_project_id = var.gcp_project_id
#   gcp_region = var.gcp_region
#   project_name = var.project_name
#
#   tags = var.tags
# }

# Azure Infrastructure
# module "azure_networking" {
#   source = "./modules/azure/networking"
#
#   environment = var.environment
#   azure_location = var.azure_location
#   azure_resource_group_name = var.azure_resource_group_name
#   project_name = var.project_name
#
#   tags = var.tags
# }

# Shared Cross-Cloud Modules
# module "shared_networking_mesh" {
#   source = "./modules/shared/networking-mesh"
#
#   depends_on = [
#     module.aws_networking,
#     module.gcp_networking,
#     module.azure_networking
#   ]
#
#   environment = var.environment
#   project_name = var.project_name
#
#   tags = var.tags
# }
