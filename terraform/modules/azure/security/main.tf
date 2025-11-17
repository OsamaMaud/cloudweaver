# Azure Security Module

resource "azurerm_key_vault" "main" {
  name                        = replace("${var.project_name}-kv-${var.environment}", "-", "")
  location                    = var.resource_group.location
  resource_group_name         = var.resource_group.name
  enabled_for_disk_encryption = true
  tenant_id                   = var.tenant_id
  sku_name                    = "standard"
  soft_delete_retention_days  = 90
  purge_protection_enabled    = var.enable_purge_protection

  network_rules {
    default_action = var.key_vault_default_action
    bypass         = ["AzureServices"]
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "azurerm_key_vault_key" "main" {
  count            = var.enable_key_vault_key ? 1 : 0
  name             = "${var.project_name}-key"
  key_vault_id     = azurerm_key_vault.main.id
  key_type         = "RSA"
  key_size         = 2048
  key_opts         = ["decrypt", "encrypt", "sign", "unwrapKey", "verify", "wrapKey"]
  rotation_policy {
    automatic {
      time_before_expiry = "P30D"
    }
    expire_after         = "P90D"
    notify_before_expiry = "P29D"
  }
}

resource "azurerm_key_vault_secret" "main" {
  count        = length(var.secrets) > 0 ? length(var.secrets) : 0
  name         = var.secrets[count.index].name
  value        = var.secrets[count.index].value
  key_vault_id = azurerm_key_vault.main.id
}

resource "azurerm_key_vault_access_policy" "main" {
  count            = length(var.access_policies) > 0 ? length(var.access_policies) : 0
  key_vault_id     = azurerm_key_vault.main.id
  tenant_id        = var.tenant_id
  object_id        = var.access_policies[count.index].object_id

  key_permissions         = var.access_policies[count.index].key_permissions
  secret_permissions      = var.access_policies[count.index].secret_permissions
  certificate_permissions = var.access_policies[count.index].certificate_permissions
}

resource "azurerm_role_assignment" "main" {
  count              = length(var.rbac_assignments) > 0 ? length(var.rbac_assignments) : 0
  scope              = azurerm_key_vault.main.id
  role_definition_id = var.rbac_assignments[count.index].role_definition_id
  principal_id       = var.rbac_assignments[count.index].principal_id
}

resource "azurerm_advanced_threat_protection" "main" {
  target_resource_id = azurerm_key_vault.main.id
  enabled            = var.enable_threat_protection
}
