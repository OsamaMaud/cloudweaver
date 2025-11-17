output "sql_server_id" {
  description = "SQL Server ID"
  value       = azurerm_sql_server.main.id
}

output "sql_server_fqdn" {
  description = "SQL Server FQDN"
  value       = azurerm_sql_server.main.fully_qualified_domain_name
}

output "database_id" {
  description = "Database ID"
  value       = azurerm_sql_database.main.id
}

output "database_name" {
  description = "Database name"
  value       = azurerm_sql_database.main.name
}
