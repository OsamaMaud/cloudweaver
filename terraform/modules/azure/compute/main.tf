# Azure Compute (VMs) Module

resource "azurerm_network_interface" "main" {
  count               = var.instance_count
  name                = "${var.project_name}-nic-${count.index + 1}"
  location            = var.resource_group.location
  resource_group_name = var.resource_group.name

  ip_configuration {
    name                          = "testConfiguration"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.enable_public_ip ? azurerm_public_ip.main[count.index].id : null
  }
}

resource "azurerm_public_ip" "main" {
  count               = var.enable_public_ip ? var.instance_count : 0
  name                = "${var.project_name}-pip-${count.index + 1}"
  location            = var.resource_group.location
  resource_group_name = var.resource_group.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_availability_set" "main" {
  name                         = "${var.project_name}-availabilityset"
  location                     = var.resource_group.location
  resource_group_name          = var.resource_group.name
  platform_fault_domain_count  = 2
  platform_update_domain_count = 2
  managed                      = true
}

resource "azurerm_virtual_machine" "main" {
  count                 = var.instance_count
  name                  = "${var.project_name}-vm-${count.index + 1}"
  location              = var.resource_group.location
  resource_group_name   = var.resource_group.name
  network_interface_ids = [azurerm_network_interface.main[count.index].id]
  vm_size               = var.vm_size
  availability_set_id   = azurerm_availability_set.main.id

  os_profile {
    computer_name  = "${var.project_name}vm${count.index + 1}"
    admin_username = var.admin_username
  }

  os_profile_linux_config {
    disable_password_authentication = true

    ssh_keys {
      path     = "/home/${var.admin_username}/.ssh/authorized_keys"
      key_data = file(var.ssh_key_path)
    }
  }

  storage_os_disk {
    name              = "${var.project_name}-osdisk-${count.index + 1}"
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = var.storage_account_type
  }

  storage_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts-gen2"
    version   = "latest"
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "azurerm_virtual_machine_extension" "custom_script" {
  count                = var.enable_custom_script ? var.instance_count : 0
  name                 = "CustomScriptExtension"
  virtual_machine_id   = azurerm_virtual_machine.main[count.index].id
  publisher            = "Microsoft.Azure.Extensions"
  type                 = "CustomScript"
  type_handler_version = "2.1"

  settings = jsonencode({
    fileUris = [var.script_uri]
    commandToExecute = var.script_command
  })
}
