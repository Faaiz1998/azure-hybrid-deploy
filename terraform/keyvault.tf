data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "app" {
  name                       = "kv-hybrid-${random_string.suffix.result}"
  location                   = var.location
  resource_group_name        = azurerm_resource_group.app.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  soft_delete_retention_days = 7
}

# You can write secrets
resource "azurerm_role_assignment" "kv_admin" {
  scope                = azurerm_key_vault.app.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

# The VMs can only read them
resource "azurerm_role_assignment" "kv_vm" {
  for_each = {
    linux = azurerm_linux_virtual_machine.linux.identity[0].principal_id
    win   = azurerm_windows_virtual_machine.win.identity[0].principal_id
  }
  scope                = azurerm_key_vault.app.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = each.value
}

output "key_vault" {
  value = azurerm_key_vault.app.name
}
