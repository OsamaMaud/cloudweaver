output "function_app_ids" {
  description = "Function App IDs"
  value       = azurerm_function_app.main[*].id
}

output "function_app_default_hostnames" {
  description = "Function App default hostnames"
  value       = azurerm_function_app.main[*].default_hostname
}

output "function_app_identity_principals" {
  description = "Function App principal IDs"
  value       = azurerm_function_app.main[*].identity[0].principal_id
}
