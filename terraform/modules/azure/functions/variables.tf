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

variable "function_count" {
  description = "Number of function apps"
  type        = number
  default     = 1
}

variable "os_type" {
  description = "OS type (Windows or Linux)"
  type        = string
  default     = "Linux"
}

variable "sku_tier" {
  description = "SKU tier"
  type        = string
  default     = "Dynamic"
}

variable "sku_size" {
  description = "SKU size"
  type        = string
  default     = "Y1"
}

variable "app_settings" {
  description = "App settings"
  type        = map(string)
  default     = {}
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID"
  type        = string
  default     = ""
}
