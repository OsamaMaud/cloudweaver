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

variable "admin_username" {
  description = "Admin username"
  type        = string
  default     = "sqladmin"
}

variable "admin_password" {
  description = "Admin password"
  type        = string
  sensitive   = true
}

variable "database_name" {
  description = "Database name"
  type        = string
  default     = "main"
}

variable "edition" {
  description = "Database edition"
  type        = string
  default     = "Standard"
}

variable "service_objective_name" {
  description = "Service objective name"
  type        = string
  default     = "S1"
}

variable "collation" {
  description = "Database collation"
  type        = string
  default     = "SQL_Latin1_General_CP1_CI_AS"
}

variable "firewall_start_ip" {
  description = "Firewall start IP"
  type        = string
  default     = "0.0.0.0"
}

variable "firewall_end_ip" {
  description = "Firewall end IP"
  type        = string
  default     = "0.0.0.0"
}

variable "threat_detection_emails" {
  description = "Threat detection emails"
  type        = list(string)
  default     = []
}

variable "storage_endpoint" {
  description = "Audit storage endpoint"
  type        = string
  default     = ""
}

variable "storage_account_key" {
  description = "Audit storage account key"
  type        = string
  default     = ""
  sensitive   = true
}

variable "audit_retention_days" {
  description = "Audit retention days"
  type        = number
  default     = 30
}

variable "cpu_alert_threshold" {
  description = "CPU alert threshold"
  type        = number
  default     = 80
}

variable "action_group_id" {
  description = "Action group ID for alerts"
  type        = string
  default     = ""
}
