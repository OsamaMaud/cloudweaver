# GCP Cloud SQL Module

resource "google_sql_database_instance" "main" {
  name             = "${var.project_name}-db-${var.environment}"
  database_version = var.database_version
  region           = var.gcp_region
  deletion_protection = var.deletion_protection

  settings {
    tier = var.machine_type
    availability_type = var.availability_type
    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = true
      transaction_log_retention_days = 7
    }

    ip_configuration {
      require_ssl = true
      private_network = var.network_id
      ipv4_enabled = false
    }

    database_flags {
      name  = "cloudsql_iam_authentication"
      value = "on"
    }

    insights_config {
      query_insights_enabled = var.enable_query_insights
    }
  }

  labels = {
    environment = var.environment
    project     = var.project_name
  }
}

resource "google_sql_database" "main" {
  name     = var.database_name
  instance = google_sql_database_instance.main.name
}

resource "google_sql_user" "main" {
  count    = var.create_database_user ? 1 : 0
  name     = var.database_user
  instance = google_sql_database_instance.main.name
  type     = "CLOUD_IAM_USER"
}

resource "random_password" "db_password" {
  length  = 32
  special = true
}

resource "google_sql_user" "password_user" {
  count    = var.enable_password_auth ? 1 : 0
  name     = var.database_user_password
  instance = google_sql_database_instance.main.name
  password = random_password.db_password.result
}

resource "google_monitoring_alert_policy" "cpu" {
  display_name = "${var.project_name}-db-cpu-${var.environment}"
  combiner     = "OR"

  conditions {
    display_name = "CPU utilization above 80%"

    condition_threshold {
      filter = "metric.type=\"cloudsql.googleapis.com/database/cpu/utilization\" AND resource.type=\"cloudsql_database\" AND resource.labels.database_id=\"${var.gcp_project_id}:${google_sql_database_instance.main.name}\""

      duration   = "300s"
      comparison = "COMPARISON_GT"
      threshold_value = 0.8

      aggregations {
        alignment_period  = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }

  notification_channels = var.notification_channels
}

resource "google_sql_database_instance_backup" "backup" {
  count       = var.enable_on_demand_backup ? 1 : 0
  instance    = google_sql_database_instance.main.name
  description = "On-demand backup of ${var.project_name}-${var.environment}"
}
