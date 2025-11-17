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

variable "service_count" {
  description = "Number of app services"
  type        = number
  default     = 1
}

variable "app_service_plan_kind" {
  description = "App Service Plan kind"
  type        = string
  default     = "Linux"
}

variable "reserved" {
  description = "Reserved for Linux"
  type        = bool
  default     = true
}

variable "sku_tier" {
  description = "SKU tier"
  type        = string
  default     = "Standard"
}

variable "sku_size" {
  description = "SKU size"
  type        = string
  default     = "S1"
}

variable "always_on" {
  description = "Always on"
  type        = bool
  default     = true
}

variable "dotnet_framework_version" {
  description = ".NET framework version"
  type        = string
  default     = "v4.0"
}

variable "app_settings" {
  description = "App settings"
  type        = map(string)
  default     = {}
}

variable "enable_staging_slot" {
  description = "Enable staging slot"
  type        = bool
  default     = false
}

variable "custom_domain_names" {
  description = "Custom domain names"
  type        = list(string)
  default     = []
}
