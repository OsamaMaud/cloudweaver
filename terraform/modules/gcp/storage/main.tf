# GCP Cloud Storage Module

resource "google_storage_bucket" "main" {
  name          = "${var.project_name}-storage-${var.gcp_project_id}-${var.environment}"
  location      = var.gcp_region
  force_destroy = var.force_destroy
  uniform_bucket_level_access = true

  encryption {
    default_kms_key_name = var.kms_key_name
  }

  versioning {
    enabled = var.enable_versioning
  }

  lifecycle_rule {
    condition {
      num_newer_versions = 3
    }
    action {
      type = "Delete"
    }
  }

  dynamic "lifecycle_rule" {
    for_each = var.lifecycle_rules
    content {
      condition {
        age = lifecycle_rule.value.age_days
      }
      action {
        type          = lifecycle_rule.value.action_type
        storage_class = lifecycle_rule.value.storage_class
      }
    }
  }

  labels = {
    environment = var.environment
    project     = var.project_name
  }
}

resource "google_storage_bucket_iam_binding" "main" {
  bucket = google_storage_bucket.main.name
  role   = "roles/storage.objectViewer"

  members = var.bucket_viewers
}

resource "google_storage_bucket_iam_binding" "editor" {
  bucket = google_storage_bucket.main.name
  role   = "roles/storage.objectEditor"

  members = var.bucket_editors
}

resource "google_storage_bucket_object" "sample" {
  count  = var.create_sample_object ? 1 : 0
  name   = "sample.txt"
  bucket = google_storage_bucket.main.name
  content = "CloudWeaver Storage Bucket"
}

resource "google_monitoring_alert_policy" "bucket_size" {
  count        = var.enable_size_monitoring ? 1 : 0
  display_name = "${var.project_name}-bucket-size-${var.environment}"
  combiner     = "OR"

  conditions {
    display_name = "Bucket size above threshold"

    condition_threshold {
      filter = "metric.type=\"storage.googleapis.com/storage/total_bytes\" AND resource.type=\"gcs_bucket\" AND resource.labels.bucket_name=\"${google_storage_bucket.main.name}\""

      duration   = "300s"
      comparison = "COMPARISON_GT"
      threshold_value = var.size_threshold_gb * 1024 * 1024 * 1024

      aggregations {
        alignment_period  = "60s"
        per_series_aligner = "ALIGN_MAX"
      }
    }
  }

  notification_channels = var.notification_channels
}
