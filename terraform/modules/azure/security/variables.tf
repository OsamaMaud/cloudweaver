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

variable "tenant_id" {
  description = "Azure tenant ID"
  type        = string
}

variable "enable_purge_protection" {
  description = "Enable purge protection"
  type        = bool
  default     = true
}

variable "key_vault_default_action" {
  description = "Key Vault default action"
  type        = string
  default     = "Allow"
}

variable "enable_key_vault_key" {
  description = "Enable Key Vault key creation"
  type        = bool
  default     = true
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

variable "access_policies" {
  description = "Key Vault access policies"
  type = list(object({
    object_id               = string
    key_permissions         = list(string)
    secret_permissions      = list(string)
    certificate_permissions = list(string)
  }))
  default = []
}

variable "rbac_assignments" {
  description = "RBAC role assignments"
  type = list(object({
    role_definition_id = string
    principal_id       = string
  }))
  default = []
}

variable "enable_threat_protection" {
  description = "Enable advanced threat protection"
  type        = bool
  default     = true
}
