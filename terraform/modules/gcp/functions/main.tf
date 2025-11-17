# GCP Cloud Functions Module

resource "google_cloudfunctions_function" "main" {
  count       = var.function_count
  name        = "${var.project_name}-${var.function_names[count.index]}-${var.environment}"
  runtime     = var.runtime
  available_memory_mb = var.memory_mb
  source_archive_bucket = google_storage_bucket.functions.name
  source_archive_object = google_storage_bucket_object.functions[count.index].name
  event_trigger {
    event_type = var.event_types[count.index]
    resource   = var.event_resources[count.index]
  }
  entry_point = var.entry_points[count.index]
  service_account_email = google_service_account.functions.email
  
  environment_variables = merge(
    {
      ENVIRONMENT = var.environment
      PROJECT_ID  = var.gcp_project_id
    },
    var.environment_variables
  )

  labels = {
    environment = var.environment
    project     = var.project_name
  }
}

resource "google_cloudfunctions_function_iam_member" "main" {
  count              = var.function_count
  cloud_function     = google_cloudfunctions_function.main[count.index].name
  role               = "roles/cloudfunctions.invoker"
  member             = "serviceAccount:${google_service_account.functions.email}"
}

resource "google_service_account" "functions" {
  account_id   = "${var.project_name}-functions"
  display_name = "Cloud Functions service account"
}

resource "google_project_iam_binding" "functions_logging" {
  project = var.gcp_project_id
  role    = "roles/logging.logWriter"

  members = [
    "serviceAccount:${google_service_account.functions.email}"
  ]
}

resource "google_project_iam_binding" "functions_monitoring" {
  project = var.gcp_project_id
  role    = "roles/monitoring.metricWriter"

  members = [
    "serviceAccount:${google_service_account.functions.email}"
  ]
}

resource "google_storage_bucket" "functions" {
  name          = "${var.project_name}-functions-${var.gcp_project_id}"
  location      = var.gcp_region
  force_destroy = true

  uniform_bucket_level_access = true

  labels = {
    environment = var.environment
    project     = var.project_name
  }
}

resource "google_storage_bucket_object" "functions" {
  count  = var.function_count
  name   = "${var.function_names[count.index]}-source.zip"
  bucket = google_storage_bucket.functions.name
  source = var.source_files[count.index]
}
