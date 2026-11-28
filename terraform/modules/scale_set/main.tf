terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 5.14.0"
    }
  }
}


# VM scale set for app deployment
resource "azurerm_linux_virtual_machine_scale_set" "app_fleet" {
  admin_username      = var.username
  location            = var.location
  name                = var.scale_set_name
  resource_group_name = var.resource_group_name
  sku                 = var.vm_cale_set_sku
  instances           = 2

  admin_ssh_key {
    username   = var.username
    public_key = var.first_public_key
  }

  source_image_reference {
    publisher = var.vm_sir_publisher
    sku       = var.vm_sir_sku
    version   = var.vm_sir_ver
    offer     = var.vm_sir_offer
  }

  os_disk {
    storage_account_type = var.vm_storage_type
    caching              = var.vm_disk_caching
    disk_size_gb         = var.vm_disk_size
  }

  scale_in {
    rule = "Default"
  }

  network_interface {
    name                      = "app_net_conf"
    primary                   = true
    network_security_group_id = var.priv_sgr_app_id

    ip_configuration {
      name                                   = "app_ip"
      primary                                = true
      subnet_id                              = var.priv_subnet_app_id
      load_balancer_backend_address_pool_ids = [var.lb_addr_pool_id]
    }
  }
}