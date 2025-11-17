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

variable "database_version" {
  description = "Database version (POSTGRES_13, MYSQL_8_0, MYSQL_5_7)"
  type        = string
  default     = "POSTGRES_13"
}

variable "machine_type" {
  description = "Machine type (db-f1-micro, db-g1-small, etc.)"
  type        = string
  default     = "db-f1-micro"
}

variable "availability_type" {
  description = "Availability type (REGIONAL, ZONAL)"
  type        = string
  default     = "REGIONAL"
}

variable "network_id" {
  description = "VPC network ID"
  type        = string
}

variable "database_name" {
  description = "Database name"
  type        = string
  default     = "main"
}

variable "database_user" {
  description = "Database user"
  type        = string
  default     = "app_user"
}

variable "database_user_password" {
  description = "Database user for password auth"
  type        = string
  default     = "app_user_pwd"
}

variable "create_database_user" {
  description = "Create Cloud IAM database user"
  type        = bool
  default     = true
}

variable "enable_password_auth" {
  description = "Enable password-based authentication"
  type        = bool
  default     = true
}

variable "enable_query_insights" {
  description = "Enable Query Insights"
  type        = bool
  default     = true
}

variable "enable_on_demand_backup" {
  description = "Create on-demand backup"
  type        = bool
  default     = false
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = true
}

variable "notification_channels" {
  description = "Notification channels for alarms"
  type        = list(string)
  default     = []
}
