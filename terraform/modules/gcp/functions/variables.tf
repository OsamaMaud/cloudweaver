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

variable "function_names" {
  description = "Function names"
  type        = list(string)
  default     = ["function1"]
}

variable "function_count" {
  description = "Number of functions"
  type        = number
  default     = 1
}

variable "runtime" {
  description = "Function runtime"
  type        = string
  default     = "python39"
}

variable "memory_mb" {
  description = "Memory in MB"
  type        = number
  default     = 256
}

variable "entry_points" {
  description = "Entry point functions"
  type        = list(string)
  default     = ["main"]
}

variable "event_types" {
  description = "Event trigger types"
  type        = list(string)
  default     = ["google.pubsub.topic.publish"]
}

variable "event_resources" {
  description = "Event trigger resources"
  type        = list(string)
  default     = []
}

variable "source_files" {
  description = "Source file paths"
  type        = list(string)
  default     = []
}

variable "environment_variables" {
  description = "Environment variables"
  type        = map(string)
  default     = {}
}
