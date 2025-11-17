output "network_id" {
  description = "GCP VPC network ID"
  value       = google_compute_network.main.id
}

output "network_name" {
  description = "GCP VPC network name"
  value       = google_compute_network.main.name
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = google_compute_subnetwork.public[*].id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = google_compute_subnetwork.private[*].id
}

output "router_id" {
  description = "Cloud Router ID"
  value       = google_compute_router.main.id
}
