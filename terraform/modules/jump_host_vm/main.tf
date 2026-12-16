terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 5.14.0"
    }
  }
}

resource "azurerm_linux_virtual_machine" "jump_host" {
  location              = var.location
  resource_group_name   = var.resource_group_name
  name                  = "jump-host"
  size                  = var.jump_size
  admin_username        = var.username
  network_interface_ids = [azurerm_network_interface.jump_net_interface.id]

  admin_ssh_key {
    username   = var.username
    public_key = var.first_public_key
  }

  os_disk {
    caching              = var.vm_disk_caching
    storage_account_type = var.jump_storage_type
  }

  source_image_reference {
    publisher = var.jump_sir_publisher
    sku       = var.jump_sir_sku
    version   = var.jump_sir_ver
    offer     = var.jump_sir_offer
  }
}


# Supply Static IP for the Jump Host
resource "azurerm_public_ip" "static_ip" {
  name                = "static_ip_jump_host"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "jump_net_interface" {
  name                  = "jump_net_interface"
  location              = var.location
  resource_group_name   = var.resource_group_name

  ip_configuration {
    name                          = "external"
    subnet_id                     = var.pub_subnet_jump_id
    private_ip_address_allocation = var.jump_ip_alloc
    public_ip_address_id          = azurerm_public_ip.static_ip.id
  }
}