locals {
  vms     = toset(["linux", "win"])
  vm_size = "Standard_D2lds_v5"
}

resource "azurerm_public_ip" "vm" {
  for_each            = local.vms
  name                = "pip-${each.key}"
  location            = var.location
  resource_group_name = azurerm_resource_group.app.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "vm" {
  for_each            = local.vms
  name                = "nic-${each.key}"
  location            = var.location
  resource_group_name = azurerm_resource_group.app.name

  ip_configuration {
    name                          = "primary"
    subnet_id                     = azurerm_subnet.web.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm[each.key].id
  }
}

resource "azurerm_linux_virtual_machine" "linux" {
  name                = "vm-linux"
  location            = var.location
  resource_group_name = azurerm_resource_group.app.name
  size                = local.vm_size

  identity {
    type = "SystemAssigned"
  }
  admin_username        = "azureuser"
  network_interface_ids = [azurerm_network_interface.vm["linux"].id]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file(pathexpand("~/.ssh/azure-hybrid.pub"))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}

resource "random_password" "win" {
  length      = 24
  min_lower   = 1
  min_upper   = 1
  min_numeric = 1
  min_special = 1
}

resource "azurerm_windows_virtual_machine" "win" {
  name                = "vm-win"
  location            = var.location
  resource_group_name = azurerm_resource_group.app.name
  size                = local.vm_size

  identity {
    type = "SystemAssigned"
  }
  admin_username        = "azureuser"
  admin_password        = random_password.win.result
  network_interface_ids = [azurerm_network_interface.vm["win"].id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-azure-edition"
    version   = "latest"
  }
}

resource "azurerm_virtual_machine_extension" "win_ssh" {
  name                 = "openssh"
  virtual_machine_id   = azurerm_windows_virtual_machine.win.id
  publisher            = "Microsoft.Azure.OpenSSH"
  type                 = "WindowsOpenSSH"
  type_handler_version = "3.0"
}

output "public_ips" {
  value = { for k, v in azurerm_public_ip.vm : k => v.ip_address }
}

output "win_password" {
  value     = random_password.win.result
  sensitive = true
}
