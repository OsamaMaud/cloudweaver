output "aws_region" {
  description = "AWS region used"
  value       = var.aws_region
}

output "gcp_project_id" {
  description = "GCP project ID"
  value       = var.gcp_project_id
}

output "azure_subscription_id" {
  description = "Azure subscription ID"
  value       = var.azure_subscription_id
  sensitive   = true
}

output "environment" {
  description = "Environment name"
  value       = var.environment
}

output "project_name" {
  description = "Project name"
  value       = var.project_name
}

# AWS Module Outputs (will be populated as modules are added)
# output "aws_vpc_id" {
#   description = "AWS VPC ID"
#   value       = module.aws_networking.vpc_id
# }

# GCP Module Outputs (will be populated as modules are added)
# output "gcp_network_id" {
#   description = "GCP Network ID"
#   value       = module.gcp_networking.network_id
# }

# Azure Module Outputs (will be populated as modules are added)
# output "azure_vnet_id" {
#   description = "Azure VNet ID"
#   value       = module.azure_networking.vnet_id
# }
