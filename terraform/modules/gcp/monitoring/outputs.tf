output "notification_channel_email" {
  description = "Email notification channel"
  value       = var.alert_emails != [] ? google_monitoring_notification_channel.email[0].id : null
}

output "notification_channel_slack" {
  description = "Slack notification channel"
  value       = var.enable_slack_notifications ? google_monitoring_notification_channel.slack[0].id : null
}

output "dashboard_id" {
  description = "Dashboard ID"
  value       = google_monitoring_dashboard.main.id
}
