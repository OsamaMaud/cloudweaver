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

variable "account_tier" {
  description = "Storage account tier"
  type        = string
  default     = "Standard"
}

variable "account_replication_type" {
  description = "Replication type"
  type        = string
  default     = "LRS"
}

variable "container_names" {
  description = "Container names"
  type        = list(string)
  default     = []
}

variable "container_access_type" {
  description = "Container access type"
  type        = string
  default     = "private"
}

variable "default_network_action" {
  description = "Default network action"
  type        = string
  default     = "Allow"
}

variable "network_bypass" {
  description = "Network bypass"
  type        = list(string)
  default     = ["AzureServices"]
}

variable "allowed_subnet_ids" {
  description = "Allowed subnet IDs"
  type        = list(string)
  default     = []
}

variable "enable_cmk" {
  description = "Enable customer-managed keys"
  type        = bool
  default     = false
}

variable "key_vault_id" {
  description = "Key Vault ID"
  type        = string
  default     = ""
}

variable "key_vault_key_name" {
  description = "Key Vault key name"
  type        = string
  default     = ""
}

variable "blob_delete_retention_days" {
  description = "Blob delete retention days"
  type        = number
  default     = 7
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID"
  type        = string
  default     = ""
}
