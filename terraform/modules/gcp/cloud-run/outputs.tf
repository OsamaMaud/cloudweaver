output "service_urls" {
  description = "Cloud Run service URLs"
  value       = google_cloud_run_service.main[*].status[0].url
}

output "service_names" {
  description = "Cloud Run service names"
  value       = google_cloud_run_service.main[*].name
}

output "service_account_emails" {
  description = "Service account emails"
  value       = google_service_account.cloudrun[*].email
}
