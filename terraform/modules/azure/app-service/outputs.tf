output "app_service_ids" {
  description = "App Service IDs"
  value       = azurerm_app_service.main[*].id
}

output "app_service_default_hostnames" {
  description = "App Service default hostnames"
  value       = azurerm_app_service.main[*].default_site_hostname
}

output "app_service_outbound_ips" {
  description = "App Service outbound IPs"
  value       = azurerm_app_service.main[*].outbound_ip_addresses
}

output "app_service_plan_id" {
  description = "App Service Plan ID"
  value       = azurerm_app_service_plan.main.id
}
