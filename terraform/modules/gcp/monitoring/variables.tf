variable "project_name" {
  description = "Project name"
  type        = string
}

variable "gcp_project_id" {
  description = "GCP project ID"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "alert_emails" {
  description = "Alert email addresses"
  type        = list(string)
  default     = []
}

variable "enable_slack_notifications" {
  description = "Enable Slack notifications"
  type        = bool
  default     = false
}

variable "slack_channel" {
  description = "Slack channel name"
  type        = string
  default     = "#alerts"
}

variable "slack_webhook_url" {
  description = "Slack webhook URL"
  type        = string
  default     = ""
  sensitive   = true
}

variable "enable_log_sink" {
  description = "Enable log sink"
  type        = bool
  default     = true
}

variable "log_sink_destination" {
  description = "Log sink destination"
  type        = string
  default     = ""
}

variable "log_filter" {
  description = "Log filter"
  type        = string
  default     = "severity >= DEFAULT"
}

variable "enable_uptime_checks" {
  description = "Enable uptime checks"
  type        = bool
  default     = true
}

variable "uptime_check_host" {
  description = "Uptime check host"
  type        = string
  default     = "example.com"
}

variable "uptime_check_path" {
  description = "Uptime check path"
  type        = string
  default     = "/"
}

variable "uptime_check_regions" {
  description = "Uptime check regions"
  type        = list(string)
  default     = ["USA", "EUROPE", "ASIA_PACIFIC"]
}

variable "notification_channels" {
  description = "Notification channels"
  type        = list(string)
  default     = []
}
