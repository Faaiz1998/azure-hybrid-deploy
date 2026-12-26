variable "jenkins_object_id" {
  type = string
}

resource "random_string" "suffix" {
  length  = 8
  upper   = false
  special = false
}

resource "azurerm_storage_account" "artifacts" {
  name                            = "start${random_string.suffix.result}"
  resource_group_name             = azurerm_resource_group.app.name
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
}

resource "azurerm_storage_container" "artifacts" {
  name               = "artifacts"
  storage_account_id = azurerm_storage_account.artifacts.id
}

resource "azurerm_role_assignment" "jenkins_artifacts" {
  scope                = azurerm_storage_container.artifacts.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.jenkins_object_id
}

output "artifact_account" {
  value = azurerm_storage_account.artifacts.name
}
