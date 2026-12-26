resource "azurerm_monitor_action_group" "email" {
  name                = "ag-hybrid"
  resource_group_name = azurerm_resource_group.app.name
  short_name          = "hybrid"

  email_receiver {
    name          = "me"
    email_address = var.alert_email
  }
}

resource "azurerm_monitor_metric_alert" "backend" {
  name                = "alert-backend-unhealthy"
  resource_group_name = azurerm_resource_group.app.name
  scopes              = [azurerm_lb.web.id]
  description         = "A server is failing the load balancer health probe"
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Network/loadBalancers"
    metric_name      = "DipAvailability"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 90
  }

  action {
    action_group_id = azurerm_monitor_action_group.email.id
  }
}
