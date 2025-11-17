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

variable "subnet_id" {
  description = "Subnet ID"
  type        = string
}

variable "instance_count" {
  description = "Number of instances"
  type        = number
  default     = 1
}

variable "vm_size" {
  description = "VM size"
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Admin username"
  type        = string
  default     = "azureuser"
}

variable "ssh_key_path" {
  description = "Path to SSH public key"
  type        = string
}

variable "storage_account_type" {
  description = "Storage account type"
  type        = string
  default     = "Standard_LRS"
}

variable "enable_public_ip" {
  description = "Enable public IP"
  type        = bool
  default     = false
}

variable "enable_custom_script" {
  description = "Enable custom script extension"
  type        = bool
  default     = false
}

variable "script_uri" {
  description = "Custom script URI"
  type        = string
  default     = ""
}

variable "script_command" {
  description = "Script command to execute"
  type        = string
  default     = "bash script.sh"
}
