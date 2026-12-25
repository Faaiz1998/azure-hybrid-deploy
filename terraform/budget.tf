variable "alert_email" {
  type = string
}

data "azurerm_subscription" "current" {}

resource "azurerm_consumption_budget_subscription" "monthly" {
  name            = "hybrid-monthly"
  subscription_id = data.azurerm_subscription.current.id
  amount          = 50
  time_grain      = "Monthly"

  time_period {
    start_date = "2026-12-01T00:00:00Z"
  }

  notification {
    operator       = "GreaterThan"
    threshold      = 50
    contact_emails = [var.alert_email]
  }
}
