output "instance_group_id" {
  description = "Instance group ID"
  value       = google_compute_instance_group_manager.main.id
}

output "instance_group_name" {
  description = "Instance group name"
  value       = google_compute_instance_group_manager.main.name
}

output "instance_template_id" {
  description = "Instance template ID"
  value       = google_compute_instance_template.main.id
}

output "service_account_email" {
  description = "Service account email"
  value       = google_service_account.compute.email
}
