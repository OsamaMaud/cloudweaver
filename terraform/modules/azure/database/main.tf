# Azure SQL Database Module

resource "azurerm_sql_server" "main" {
  name                         = "${var.project_name}-sqlserver-${var.environment}"
  location                     = var.resource_group.location
  resource_group_name          = var.resource_group.name
  version                      = "12.0"
  administrator_login          = var.admin_username
  administrator_login_password = var.admin_password

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "azurerm_sql_database" "main" {
  name                = var.database_name
  server_name         = azurerm_sql_server.main.name
  location            = var.resource_group.location
  resource_group_name = var.resource_group.name
  edition             = var.edition
  requested_service_objective_name = var.service_objective_name
  collation           = var.collation

  threat_detection_policy {
    enabled              = true
    threat_types         = ["Sql_Injection", "Sql_Injection_Vulnerability"]
    retention_days       = 30
    email_addresses      = var.threat_detection_emails
    use_server_default   = true
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "azurerm_sql_server_firewall_rule" "main" {
  name                = "${var.project_name}-firewall-rule"
  resource_group_name = var.resource_group.name
  server_name         = azurerm_sql_server.main.name
  start_ip_address    = var.firewall_start_ip
  end_ip_address      = var.firewall_end_ip
}

resource "azurerm_sql_server_firewall_rule" "azure_services" {
  name                = "AllowAzureServices"
  resource_group_name = var.resource_group.name
  server_name         = azurerm_sql_server.main.name
  start_ip_address    = "0.0.0.0"
  end_ip_address      = "0.0.0.0"
}

resource "azurerm_sql_server_extended_auditing_policy" "main" {
  server_id                               = azurerm_sql_server.main.id
  storage_endpoint                        = var.storage_endpoint
  storage_account_access_key              = var.storage_account_key
  storage_account_access_key_is_secondary = false
  retention_in_days                       = var.audit_retention_days
}

resource "azurerm_monitor_metric_alert" "sql_cpu" {
  name                = "${var.project_name}-sql-cpu-alert"
  resource_group_name = var.resource_group.name
  scopes              = [azurerm_sql_database.main.id]
  description         = "Alert when SQL CPU is high"
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"
  metric_name         = "cpu_percent"
  operator            = "GreaterThan"
  threshold           = var.cpu_alert_threshold

  action {
    action_group_id = var.action_group_id
  }
}
