variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "resource_group" {
  description = "Resource group"
  type = object({
    name     = string
    location = string
  })
}

variable "law_sku" {
  description = "Log Analytics Workspace SKU"
  type        = string
  default     = "PerGB2018"
}

variable "retention_in_days" {
  description = "Retention in days"
  type        = number
  default     = 30
}

variable "application_type" {
  description = "Application Insights type"
  type        = string
  default     = "web"
}

variable "action_group_short_name" {
  description = "Action group short name"
  type        = string
  default     = "CW-AG"
}

variable "email_receivers" {
  description = "Email receivers"
  type = list(object({
    name  = string
    email = string
  }))
  default = []
}

variable "enable_cpu_alert" {
  description = "Enable CPU alert"
  type        = bool
  default     = true
}

variable "enable_memory_alert" {
  description = "Enable memory alert"
  type        = bool
  default     = true
}

variable "cpu_threshold" {
  description = "CPU threshold"
  type        = number
  default     = 80
}

variable "memory_threshold" {
  description = "Memory threshold in bytes"
  type        = number
  default     = 1073741824 # 1 GB
}

variable "alert_scopes" {
  description = "Alert scopes"
  type        = list(string)
  default     = []
}
