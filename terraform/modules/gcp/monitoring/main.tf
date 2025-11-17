# GCP Cloud Monitoring Module

resource "google_monitoring_notification_channel" "email" {
  count           = length(var.alert_emails) > 0 ? 1 : 0
  display_name    = "${var.project_name}-email-${var.environment}"
  type            = "email"
  labels          = {
    email_address = var.alert_emails[0]
  }
  enabled         = true
}

resource "google_monitoring_notification_channel" "slack" {
  count           = var.enable_slack_notifications ? 1 : 0
  display_name    = "${var.project_name}-slack-${var.environment}"
  type            = "slack"
  labels          = {
    channel_name = var.slack_channel
  }
  sensitive_labels {
    auth_token = var.slack_webhook_url
  }
  enabled         = true
}

resource "google_monitoring_dashboard" "main" {
  dashboard_json = jsonencode({
    displayName = "${var.project_name}-dashboard-${var.environment}"
    gridLayout = {
      widgets = [
        {
          title = "CPU Utilization"
          xyChart = {
            dataSets = [{
              timeSeriesQuery = {
                timeSeriesFilter = {
                  filter = "metric.type=\"compute.googleapis.com/instance/cpu/utilization\""
                }
              }
            }]
          }
        },
        {
          title = "Memory Usage"
          xyChart = {
            dataSets = [{
              timeSeriesQuery = {
                timeSeriesFilter = {
                  filter = "metric.type=\"compute.googleapis.com/instance/memory/utilization\""
                }
              }
            }]
          }
        },
        {
          title = "Network Traffic"
          xyChart = {
            dataSets = [{
              timeSeriesQuery = {
                timeSeriesFilter = {
                  filter = "metric.type=\"compute.googleapis.com/instance/network/received_bytes_count\""
                }
              }
            }]
          }
        }
      ]
    }
  })
}

resource "google_logging_project_sink" "main" {
  count           = var.enable_log_sink ? 1 : 0
  name            = "${var.project_name}-log-sink-${var.environment}"
  destination     = var.log_sink_destination
  filter          = var.log_filter
  unique_writer_identity = true
}

resource "google_project_iam_binding" "log_sink_writer" {
  count   = var.enable_log_sink ? 1 : 0
  project = var.gcp_project_id
  role    = "roles/logging.logWriter"

  members = [
    google_logging_project_sink.main[0].writer_identity
  ]
}

resource "google_monitoring_uptime_check_config" "main" {
  count           = var.enable_uptime_checks ? 1 : 0
  display_name    = "${var.project_name}-uptime-${var.environment}"
  timeout         = "10s"
  period          = "60s"

  http_check {
    path           = var.uptime_check_path
    port           = 443
    use_ssl        = true
    request_method = "GET"
  }

  monitored_resource {
    type = "uptime-url"
    labels = {
      host = var.uptime_check_host
    }
  }

  selected_regions = var.uptime_check_regions
}

resource "google_monitoring_alert_policy" "uptime" {
  count        = var.enable_uptime_checks ? 1 : 0
  display_name = "${var.project_name}-uptime-alert-${var.environment}"
  combiner     = "OR"

  conditions {
    display_name = "Uptime check failed"

    condition_threshold {
      filter          = "metric.type=\"monitoring.googleapis.com/uptime_check/check_passed\" AND resource.type=\"uptime-url\" AND resource.labels.host=\"${var.uptime_check_host}\""
      comparison      = "COMPARISON_LT"
      threshold_value = 1
      duration        = "60s"

      aggregations {
        alignment_period  = "60s"
        per_series_aligner = "ALIGN_FRACTION_TRUE"
      }
    }
  }

  notification_channels = var.notification_channels
}
