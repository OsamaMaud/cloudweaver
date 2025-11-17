# Azure Storage Module

resource "azurerm_storage_account" "main" {
  name                     = replace("${var.project_name}sa${var.environment}", "-", "")
  location                 = var.resource_group.location
  resource_group_name      = var.resource_group.name
  account_tier             = var.account_tier
  account_replication_type = var.account_replication_type
  https_traffic_only_enabled = true
  min_tls_version          = "TLS1_2"

  blob_properties {
    delete_retention_policy {
      days = var.blob_delete_retention_days
    }
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "azurerm_storage_container" "main" {
  count                 = length(var.container_names)
  name                  = var.container_names[count.index]
  storage_account_name  = azurerm_storage_account.main.name
  container_access_type = var.container_access_type
}

resource "azurerm_storage_account_network_rules" "main" {
  storage_account_id         = azurerm_storage_account.main.id
  default_action             = var.default_network_action
  bypass                     = var.network_bypass
  virtual_network_subnet_ids = var.allowed_subnet_ids
}

resource "azurerm_storage_account_customer_managed_key" "main" {
  count              = var.enable_cmk ? 1 : 0
  storage_account_id = azurerm_storage_account.main.id
  key_vault_id       = var.key_vault_id
  key_name           = var.key_vault_key_name
}

resource "azurerm_monitor_diagnostic_setting" "storage" {
  name               = "${var.project_name}-storage-diagnostics"
  target_resource_id = azurerm_storage_account.main.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category = "StorageRead"
  }

  metric {
    category = "Transaction"
    enabled  = true
  }
}
