# Azure App Service Module

resource "azurerm_app_service_plan" "main" {
  name                = "${var.project_name}-appplan-${var.environment}"
  location            = var.resource_group.location
  resource_group_name = var.resource_group.name
  kind                = var.app_service_plan_kind
  reserved            = var.reserved

  sku {
    tier = var.sku_tier
    size = var.sku_size
  }
}

resource "azurerm_app_service" "main" {
  count               = var.service_count
  name                = "${var.project_name}-app-${count.index + 1}-${var.environment}"
  location            = var.resource_group.location
  resource_group_name = var.resource_group.name
  app_service_plan_id = azurerm_app_service_plan.main.id

  app_settings = merge(
    {
      "ENVIRONMENT" = var.environment
      "PROJECT"     = var.project_name
    },
    var.app_settings
  )

  identity {
    type = "SystemAssigned"
  }

  logs {
    failed_request_tracing = true
    detailed_error_messages = true
  }

  site_config {
    always_on                = var.always_on
    min_tls_version         = "1.2"
    http2_enabled           = true
    use_32_bit_worker_process = false
    dotnet_framework_version = var.dotnet_framework_version
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "azurerm_app_service_slot" "staging" {
  count               = var.enable_staging_slot ? var.service_count : 0
  name                = "staging"
  app_service_name    = azurerm_app_service.main[count.index].name
  location            = var.resource_group.location
  resource_group_name = var.resource_group.name
  app_service_plan_id = azurerm_app_service_plan.main.id

  app_settings = var.app_settings
}

resource "azurerm_app_service_custom_hostname_binding" "main" {
  count               = length(var.custom_domain_names) > 0 ? length(var.custom_domain_names) : 0
  hostname            = var.custom_domain_names[count.index]
  app_service_name    = azurerm_app_service.main[0].name
  resource_group_name = var.resource_group.name
}
