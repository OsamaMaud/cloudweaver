output "service_account_email" {
  description = "Service account email"
  value       = google_service_account.main.email
}

output "service_account_id" {
  description = "Service account ID"
  value       = google_service_account.main.unique_id
}

output "kms_key_id" {
  description = "KMS key ID"
  value       = google_kms_crypto_key.main.id
}

output "kms_key_ring_id" {
  description = "KMS key ring ID"
  value       = google_kms_key_ring.main.id
}
