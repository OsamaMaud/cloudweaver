# Azure Monitor Module

resource "azurerm_log_analytics_workspace" "main" {
  name                = "${var.project_name}-law-${var.environment}"
  location            = var.resource_group.location
  resource_group_name = var.resource_group.name
  sku                 = var.law_sku
  retention_in_days   = var.retention_in_days

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "azurerm_application_insights" "main" {
  name                = "${var.project_name}-appinsights-${var.environment}"
  location            = var.resource_group.location
  resource_group_name = var.resource_group.name
  application_type    = var.application_type
  workspace_id        = azurerm_log_analytics_workspace.main.id

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "azurerm_monitor_action_group" "main" {
  name                = "${var.project_name}-ag-${var.environment}"
  resource_group_name = var.resource_group.name
  short_name          = var.action_group_short_name

  dynamic "email_receiver" {
    for_each = var.email_receivers
    content {
      name           = email_receiver.value.name
      email_address  = email_receiver.value.email
      use_common_alert_schema = true
    }
  }
}

resource "azurerm_monitor_metric_alert" "cpu" {
  count               = var.enable_cpu_alert ? 1 : 0
  name                = "${var.project_name}-cpu-alert"
  resource_group_name = var.resource_group.name
  scopes              = var.alert_scopes
  description         = "Alert when CPU is high"
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"
  metric_name         = "Percentage CPU"
  operator            = "GreaterThan"
  threshold           = var.cpu_threshold

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }
}

resource "azurerm_monitor_metric_alert" "memory" {
  count               = var.enable_memory_alert ? 1 : 0
  name                = "${var.project_name}-memory-alert"
  resource_group_name = var.resource_group.name
  scopes              = var.alert_scopes
  description         = "Alert when memory is high"
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"
  metric_name         = "Available Memory Bytes"
  operator            = "LessThan"
  threshold           = var.memory_threshold

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }
}

resource "azurerm_monitor_diagnostic_setting" "workspace" {
  name                       = "${var.project_name}-diag-setting"
  target_resource_id         = azurerm_log_analytics_workspace.main.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  log {
    category = "Audit"
    enabled  = true
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}
