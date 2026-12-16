terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 5.14.0"
    }
  }
}


resource "azurerm_public_ip" "gateway_ip" {
  name                = "gateway_ip"
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_nat_gateway" "app" {
  name                = "app_nat"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "Standard"
}

resource "azurerm_nat_gateway_public_ip_association" "app" {
  nat_gateway_id       = azurerm_nat_gateway.app.id
  public_ip_address_id = azurerm_public_ip.gateway_ip.id
}

resource "azurerm_subnet_nat_gateway_association" "app" {
  subnet_id      = var.priv_subnet_app_id
  nat_gateway_id = azurerm_nat_gateway.app.id
}

# # since these variables are re-used - a locals block makes this more maintainable
# locals {
#   backend_address_pool_name      = "${var.azurerm_virtual_network_name}-beap"
#   frontend_port_name             = "${var.azurerm_virtual_network_name}-feport"
#   frontend_ip_configuration_name = "${var.azurerm_virtual_network_name}-feip"
#   http_setting_name              = "${var.azurerm_virtual_network_name}-be-htst"
#   listener_name                  = "${var.azurerm_virtual_network_name}-httplstn"
#   request_routing_rule_name      = "${var.azurerm_virtual_network_name}-rqrt"
#   redirect_configuration_name    = "${var.azurerm_virtual_network_name}-rdrcfg"
# }
#
# resource "azurerm_application_gateway" "gateway" {
#   name                = "gateway"
#   resource_group_name = var.resource_group_name
#   location            = var.location
#
#   sku {
#     name     = "Standard_v2"
#     tier     = "Standard_v2"
#     capacity = 2
#   }
#
#   gateway_ip_configuration {
#     name      = "gateway_ip_configuration"
#     subnet_id = var.gateway_subnet
#   }
#
#   frontend_port {
#     name = local.frontend_port_name
#     port = 80
#   }
#
#   frontend_ip_configuration {
#     name                 = local.frontend_ip_configuration_name
#     public_ip_address_id = azurerm_public_ip.gateway_ip.id
#   }
#
#   backend_address_pool {
#     name = local.backend_address_pool_name
#   }
#
#   backend_http_settings {
#     name                  = local.http_setting_name
#     cookie_based_affinity = "Disabled"
#     port                  = 80
#     protocol              = "Http"
#     request_timeout       = 60
#   }
#
#   http_listener {
#     name                           = local.listener_name
#     frontend_ip_configuration_name = local.frontend_ip_configuration_name
#     frontend_port_name             = local.frontend_port_name
#     protocol                       = "Http"
#   }
#
#   request_routing_rule {
#     name                       = local.request_routing_rule_name
#     priority                   = 9
#     rule_type                  = "Basic"
#     http_listener_name         = local.listener_name
#     backend_address_pool_name  = local.backend_address_pool_name
#     backend_http_settings_name = local.http_setting_name
#   }
# }