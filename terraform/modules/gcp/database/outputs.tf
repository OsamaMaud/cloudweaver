output "instance_connection_name" {
  description = "Cloud SQL instance connection name"
  value       = google_sql_database_instance.main.connection_name
}

output "instance_self_link" {
  description = "Cloud SQL instance self link"
  value       = google_sql_database_instance.main.self_link
}

output "database_name" {
  description = "Database name"
  value       = google_sql_database.main.name
}

output "database_user" {
  description = "Database user"
  value       = var.database_user
}

output "db_password_secret" {
  description = "Database password (store securely)"
  value       = var.enable_password_auth ? random_password.db_password.result : null
  sensitive   = true
}
