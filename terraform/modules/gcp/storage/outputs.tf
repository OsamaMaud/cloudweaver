output "bucket_name" {
  description = "Cloud Storage bucket name"
  value       = google_storage_bucket.main.name
}

output "bucket_self_link" {
  description = "Cloud Storage bucket self link"
  value       = google_storage_bucket.main.self_link
}

output "bucket_url" {
  description = "Cloud Storage bucket URL"
  value       = "gs://${google_storage_bucket.main.name}"
}
