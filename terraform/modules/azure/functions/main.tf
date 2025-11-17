# Azure Functions Module

resource "azurerm_function_app" "main" {
  count               = var.function_count
  name                = "${var.project_name}-func-${count.index + 1}-${var.environment}"
  location            = var.resource_group.location
  resource_group_name = var.resource_group.name
  app_service_plan_id = azurerm_app_service_plan.main.id
  storage_account_name = azurerm_storage_account.main.name
  storage_account_access_key = azurerm_storage_account.main.primary_access_key
  https_only          = true
  version             = "~4"
  os_type             = var.os_type

  app_settings = merge(
    {
      ENVIRONMENT = var.environment
      PROJECT     = var.project_name
    },
    var.app_settings
  )

  identity {
    type = "SystemAssigned"
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "azurerm_app_service_plan" "main" {
  name                = "${var.project_name}-funcplan-${var.environment}"
  location            = var.resource_group.location
  resource_group_name = var.resource_group.name
  kind                = "FunctionApp"
  reserved            = var.os_type == "Linux" ? true : false

  sku {
    tier = var.sku_tier
    size = var.sku_size
  }
}

resource "azurerm_storage_account" "main" {
  name                     = replace("${var.project_name}func${var.environment}", "-", "")
  location                 = var.resource_group.location
  resource_group_name      = var.resource_group.name
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_monitor_diagnostic_setting" "function" {
  count              = var.function_count
  name               = "${var.project_name}-func-diagnostics-${count.index + 1}"
  target_resource_id = azurerm_function_app.main[count.index].id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category = "FunctionAppLogs"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}
