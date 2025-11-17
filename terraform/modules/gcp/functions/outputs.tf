output "function_names" {
  description = "Cloud Functions names"
  value       = google_cloudfunctions_function.main[*].name
}

output "service_account_email" {
  description = "Service account email"
  value       = google_service_account.functions.email
}

output "storage_bucket_name" {
  description = "Storage bucket name"
  value       = google_storage_bucket.functions.name
}
