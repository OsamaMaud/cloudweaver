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

variable "service_names" {
  description = "Cloud Run service names"
  type        = list(string)
  default     = ["service1"]
}

variable "service_count" {
  description = "Number of Cloud Run services"
  type        = number
  default     = 1
}

variable "container_images" {
  description = "Container image URIs"
  type        = list(string)
  default     = []
}

variable "container_port" {
  description = "Container port"
  type        = number
  default     = 8080
}

variable "cpu_limit" {
  description = "CPU limit"
  type        = string
  default     = "1"
}

variable "memory_limit" {
  description = "Memory limit"
  type        = string
  default     = "512Mi"
}

variable "timeout_seconds" {
  description = "Request timeout in seconds"
  type        = number
  default     = 300
}

variable "min_instances" {
  description = "Minimum instances"
  type        = number
  default     = 0
}

variable "max_instances" {
  description = "Maximum instances"
  type        = number
  default     = 100
}

variable "public_access" {
  description = "Allow public access"
  type        = bool
  default     = false
}

variable "environment_variables" {
  description = "Environment variables"
  type        = map(string)
  default     = {}
}
