# GCP Compute Engine Module

resource "google_compute_instance_template" "main" {
  name_prefix  = "${var.project_name}-compute-"
  machine_type = var.machine_type
  region       = var.gcp_region

  disk {
    source_image = data.google_compute_image.ubuntu.self_link
    disk_type    = var.boot_disk_type
    disk_size_gb = var.boot_disk_size_gb
  }

  network_interface {
    network            = var.network_id
    subnetwork         = var.subnet_id
    access_config {
      nat_ip = null
    }
  }

  service_account {
    email  = google_service_account.compute.email
    scopes = [
      "cloud-platform"
    ]
  }

  metadata = {
    startup-script = base64encode(file("${path.module}/startup-script.sh"))
    block-project-ssh-keys = "TRUE"
  }

  metadata_startup_script = var.startup_script

  labels = {
    environment = var.environment
    project     = var.project_name
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_instance_group_manager" "main" {
  name               = "${var.project_name}-compute-${var.environment}"
  base_instance_name = "${var.project_name}-compute"
  instance_template  = google_compute_instance_template.main.id
  target_size        = var.target_size
  zone               = var.gcp_zone

  named_port {
    name = "http"
    port = 80
  }

  named_port {
    name = "https"
    port = 443
  }
}

resource "google_compute_autoscaler" "main" {
  count   = var.enable_autoscaling ? 1 : 0
  name    = "${var.project_name}-compute-autoscaler"
  zone    = var.gcp_zone
  target  = google_compute_instance_group_manager.main.id

  autoscaling_policy {
    min_replicas    = var.min_instances
    max_replicas    = var.max_instances
    cooldown_period = var.cooldown_period

    cpu_utilization {
      target = var.cpu_utilization_target
    }
  }
}

resource "google_compute_firewall" "compute" {
  name    = "${var.project_name}-compute-firewall"
  network = var.network_id

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }

  source_ranges = var.allowed_cidr_blocks
}

resource "google_service_account" "compute" {
  account_id   = "${var.project_name}-compute"
  display_name = "Compute Engine service account"
}

resource "google_project_iam_binding" "compute_logging" {
  project = var.gcp_project_id
  role    = "roles/logging.logWriter"

  members = [
    "serviceAccount:${google_service_account.compute.email}"
  ]
}

resource "google_project_iam_binding" "compute_monitoring" {
  project = var.gcp_project_id
  role    = "roles/monitoring.metricWriter"

  members = [
    "serviceAccount:${google_service_account.compute.email}"
  ]
}

data "google_compute_image" "ubuntu" {
  family  = "ubuntu-2004-lts"
  project = "ubuntu-os-cloud"
}
