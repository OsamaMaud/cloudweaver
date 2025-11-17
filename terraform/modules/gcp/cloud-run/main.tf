# GCP Cloud Run Module

resource "google_cloud_run_service" "main" {
  count    = var.service_count
  name     = "${var.project_name}-${var.service_names[count.index]}-${var.environment}"
  location = var.gcp_region

  template {
    spec {
      service_account_name = google_service_account.cloudrun[count.index].email

      containers {
        image = var.container_images[count.index]

        ports {
          container_port = var.container_port
        }

        env {
          name  = "ENVIRONMENT"
          value = var.environment
        }

        dynamic "env" {
          for_each = var.environment_variables
          content {
            name  = env.key
            value = env.value
          }
        }

        resources {
          limits = {
            cpu    = var.cpu_limit
            memory = var.memory_limit
          }
        }
      }

      timeout_seconds = var.timeout_seconds
    }

    metadata {
      annotations = {
        "autoscaling.knative.dev/maxScale" = var.max_instances
        "autoscaling.knative.dev/minScale" = var.min_instances
      }
    }
  }

  traffic {
    percent          = 100
    latest_revision  = true
  }
}

resource "google_service_account" "cloudrun" {
  count    = var.service_count
  account_id   = "${var.project_name}-cloudrun-${count.index}"
  display_name = "Cloud Run service account for ${var.project_name}"
}

resource "google_cloud_run_service_iam_binding" "public" {
  count    = var.service_count
  location = google_cloud_run_service.main[count.index].location
  service  = google_cloud_run_service.main[count.index].name

  role = "roles/run.invoker"

  members = var.public_access ? [
    "allUsers"
  ] : [
    "serviceAccount:${google_service_account.cloudrun[count.index].email}"
  ]
}

resource "google_project_iam_binding" "cloudrun_basic" {
  count   = var.service_count
  project = var.gcp_project_id

  role = "roles/container.developer"

  members = [
    "serviceAccount:${google_service_account.cloudrun[count.index].email}"
  ]
}
