variable "location" {
  type    = string
  default = "southindia"
}

variable "my_ip_cidr" {
  type = string
}

resource "azurerm_resource_group" "app" {
  name     = "rg-hybrid-app"
  location = var.location
}

resource "azurerm_virtual_network" "app" {
  name                = "vnet-hybrid"
  address_space       = ["10.10.0.0/16"]
  location            = var.location
  resource_group_name = azurerm_resource_group.app.name
}

resource "azurerm_subnet" "web" {
  name                 = "snet-web"
  resource_group_name  = azurerm_resource_group.app.name
  virtual_network_name = azurerm_virtual_network.app.name
  address_prefixes     = ["10.10.1.0/24"]
}

resource "azurerm_network_security_group" "web" {
  name                = "nsg-web"
  location            = var.location
  resource_group_name = azurerm_resource_group.app.name

  security_rule {
    name                       = "allow-admin-and-web-from-my-ip"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_address_prefix      = var.my_ip_cidr
    source_port_range          = "*"
    destination_address_prefix = "*"
    destination_port_ranges    = ["22", "80", "443"]
  }
}

resource "azurerm_subnet_network_security_group_association" "web" {
  subnet_id                 = azurerm_subnet.web.id
  network_security_group_id = azurerm_network_security_group.web.id
}
