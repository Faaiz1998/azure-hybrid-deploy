resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-hybrid"
  location            = var.location
  resource_group_name = azurerm_resource_group.app.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  daily_quota_gb      = 0.5
}

locals {
  agents = {
    linux = { id = azurerm_linux_virtual_machine.linux.id, type = "AzureMonitorLinuxAgent" }
    win   = { id = azurerm_windows_virtual_machine.win.id, type = "AzureMonitorWindowsAgent" }
  }
}

resource "azurerm_virtual_machine_extension" "monitor" {
  for_each                   = local.agents
  name                       = each.value.type
  virtual_machine_id         = each.value.id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = each.value.type
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
}

resource "azurerm_monitor_data_collection_rule" "logs" {
  name                = "dcr-hybrid"
  location            = var.location
  resource_group_name = azurerm_resource_group.app.name

  destinations {
    log_analytics {
      name                  = "workspace"
      workspace_resource_id = azurerm_log_analytics_workspace.main.id
    }
  }

  data_flow {
    streams      = ["Microsoft-Syslog", "Microsoft-Event"]
    destinations = ["workspace"]
  }

  data_sources {
    syslog {
      name           = "linux-logs"
      streams        = ["Microsoft-Syslog"]
      facility_names = ["auth", "authpriv", "daemon"]
      log_levels     = ["Info", "Notice", "Warning", "Error", "Critical", "Alert", "Emergency"]
    }

    windows_event_log {
      name    = "windows-logs"
      streams = ["Microsoft-Event"]
      x_path_queries = [
        "System!*[System[(Level=1 or Level=2 or Level=3 or Level=4)]]",
        "Application!*[System[(Level=1 or Level=2 or Level=3)]]"
      ]
    }
  }
}

resource "azurerm_monitor_data_collection_rule_association" "vm" {
  for_each                = local.agents
  name                    = "dcra-${each.key}"
  target_resource_id      = each.value.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.logs.id
}
