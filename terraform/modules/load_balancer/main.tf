terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 5.14.0"
    }
  }
}


resource "azurerm_public_ip" "static_ip" {
  name                = var.static_ip_name
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_lb" "lb" {
  location            = var.location
  name                = "lb"
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
  sku_tier            = "Regional"

  frontend_ip_configuration {
    name                 = "lb_ip_conf"
    public_ip_address_id = azurerm_public_ip.static_ip.id
  }
}

resource "azurerm_lb_probe" "lb_probe" {
  loadbalancer_id     = azurerm_lb.lb.id
  name                = "lb_probe"
  port                = var.app_port
  protocol            = var.def_protocol
  interval_in_seconds = 5
  number_of_probes    = 2
}

resource "azurerm_lb_backend_address_pool" "lb_addr_pool" {
  loadbalancer_id = azurerm_lb.lb.id
  name            = "lb_address_pool"
}

resource "azurerm_lb_rule" "lb_rule" {
  loadbalancer_id                = azurerm_lb.lb.id
  name                           = "lb_rule"
  backend_port                   = var.app_port
  frontend_port                  = 80
  frontend_ip_configuration_name = azurerm_lb.lb.frontend_ip_configuration[0].name
  protocol                       = var.def_protocol
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.lb_addr_pool.id]
  load_distribution              = "Default"
  probe_id                       = azurerm_lb_probe.lb_probe.id
}




# Add VM load balancer
# resource "azurerm_linux_virtual_machine" "lb" {
#   location              = azurerm_resource_group.az_res_gr.location
#   name                  = "lb"
#   resource_group_name   = azurerm_resource_group.az_res_gr.name
#   size                  = var.lb_size
#   admin_username        = var.username
#   network_interface_ids = [azurerm_network_interface.lb_net_interface.id]
#
#   admin_ssh_key {
#     username   = var.username
#     public_key = var.first_public_key
#   }
#
#   os_disk {
#     caching              = var.vm_disk_caching
#     storage_account_type = var.lb_storage_type
#   }
#
#   source_image_reference {
#     publisher = var.lb_sir_publisher
#     sku       = var.lb_sir_sku
#     version   = var.lb_sir_ver
#     offer     = var.lb_sir_offer
#   }
# }
#

#
# resource "azurerm_network_interface" "lb_net_interface" {
#   name                = "lb_network_interface"
#   location            = azurerm_resource_group.az_res_gr.location
#   resource_group_name = azurerm_resource_group.az_res_gr.name
#
#   ip_configuration {
#     name                          = "internal"
#     subnet_id                     = azurerm_subnet.pub_sub_westus2_lb.id
#     private_ip_address_allocation = var.lb_ip_alloc
#     public_ip_address_id          = azurerm_public_ip.lb.id
#   }
# }