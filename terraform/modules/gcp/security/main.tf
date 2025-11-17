# GCP IAM & Security Module

resource "google_service_account" "main" {
  account_id   = "${var.project_name}-${var.service_name}"
  display_name = "Service account for ${var.project_name}-${var.service_name}"
}

resource "google_service_account_key" "main" {
  count            = var.create_key ? 1 : 0
  service_account_id = google_service_account.main.name
  public_key_type  = "TYPE_X509_PEM_FILE"
}

resource "google_project_iam_binding" "service_account" {
  project = var.gcp_project_id
  role    = var.iam_role

  members = [
    "serviceAccount:${google_service_account.main.email}"
  ]
}

resource "google_secret_manager_secret" "main" {
  count     = length(var.secrets) > 0 ? 1 : 0
  secret_id = "${var.project_name}-secrets-${var.environment}"

  labels = {
    environment = var.environment
    project     = var.project_name
  }
}

resource "google_secret_manager_secret_version" "main" {
  count       = length(var.secrets) > 0 ? length(var.secrets) : 0
  secret      = google_secret_manager_secret.main[0].id
  secret_data = var.secrets[count.index].value
}

resource "google_secret_manager_secret_iam_binding" "main" {
  count    = length(var.secrets) > 0 ? 1 : 0
  secret_id = google_secret_manager_secret.main[0].id
  role     = "roles/secretmanager.secretAccessor"

  members = [
    "serviceAccount:${google_service_account.main.email}"
  ]
}

resource "google_kms_key_ring" "main" {
  name     = "${var.project_name}-keyring-${var.environment}"
  location = var.kms_location
}

resource "google_kms_crypto_key" "main" {
  name            = "${var.project_name}-key-${var.environment}"
  key_ring        = google_kms_key_ring.main.id
  rotation_period = "7776000s" # 90 days

  labels = {
    environment = var.environment
    project     = var.project_name
  }
}

resource "google_kms_crypto_key_iam_binding" "service_account" {
  crypto_key_id = google_kms_crypto_key.main.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"

  members = [
    "serviceAccount:${google_service_account.main.email}"
  ]
}
