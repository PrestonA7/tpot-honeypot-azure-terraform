resource "azurerm_linux_virtual_machine" "tpot" {
  name                            = "vm-${var.prefix}"
  location                        = azurerm_resource_group.tpot.location
  resource_group_name             = azurerm_resource_group.tpot.name
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.tpot.id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = var.os_disk_size_gb
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-26_04-lts"
    sku       = "server"
    version   = "latest"
  }

  custom_data = base64encode(templatefile("${path.module}/cloud-init.yaml", {
    admin_username = var.admin_username
    web_user       = var.tpot_web_user
    web_password   = var.tpot_web_password
  }))
}

resource "azurerm_dev_test_global_vm_shutdown_schedule" "tpot" {
  count                 = var.enable_auto_shutdown ? 1 : 0
  virtual_machine_id    = azurerm_linux_virtual_machine.tpot.id
  location              = azurerm_resource_group.tpot.location
  enabled               = true
  daily_recurrence_time = var.shutdown_time
  timezone              = "Eastern Standard Time"

  notification_settings {
    enabled = false
  }
}