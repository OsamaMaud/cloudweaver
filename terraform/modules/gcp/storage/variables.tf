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

variable "gcp_region" {
  description = "GCP region"
  type        = string
}

variable "enable_versioning" {
  description = "Enable versioning"
  type        = bool
  default     = true
}

variable "kms_key_name" {
  description = "KMS key name for encryption"
  type        = string
  default     = null
}

variable "force_destroy" {
  description = "Allow deletion with objects"
  type        = bool
  default     = false
}

variable "lifecycle_rules" {
  description = "Lifecycle rules"
  type = list(object({
    age_days      = number
    action_type   = string
    storage_class = string
  }))
  default = []
}

variable "bucket_viewers" {
  description = "Bucket viewers"
  type        = list(string)
  default     = []
}

variable "bucket_editors" {
  description = "Bucket editors"
  type        = list(string)
  default     = []
}

variable "create_sample_object" {
  description = "Create sample object"
  type        = bool
  default     = false
}

variable "enable_size_monitoring" {
  description = "Enable size monitoring"
  type        = bool
  default     = true
}

variable "size_threshold_gb" {
  description = "Size threshold in GB"
  type        = number
  default     = 100
}

variable "notification_channels" {
  description = "Notification channels"
  type        = list(string)
  default     = []
}
