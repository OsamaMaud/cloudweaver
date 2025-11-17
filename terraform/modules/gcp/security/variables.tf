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

variable "service_name" {
  description = "Service name"
  type        = string
  default     = "app"
}

variable "iam_role" {
  description = "IAM role to bind"
  type        = string
  default     = "roles/compute.instanceAdmin"
}

variable "create_key" {
  description = "Create service account key"
  type        = bool
  default     = false
}

variable "secrets" {
  description = "Secrets to store"
  type = list(object({
    name  = string
    value = string
  }))
  default   = []
  sensitive = true
}

variable "kms_location" {
  description = "KMS key ring location"
  type        = string
  default     = "global"
}
