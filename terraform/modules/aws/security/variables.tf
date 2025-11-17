variable "environment" {
  description = "Environment name"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "create_app_role" {
  description = "Create application IAM role"
  type        = bool
  default     = true
}

variable "create_kms_key" {
  description = "Create KMS encryption key"
  type        = bool
  default     = true
}

variable "secrets" {
  description = "Secrets to manage"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
