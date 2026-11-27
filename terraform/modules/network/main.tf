terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 5.14.0"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}

resource "azurerm_resource_group" "az_res_gr" {
  location = var.location
  name     = var.resource_group_name
}

# Azure Virtual Network
resource "azurerm_virtual_network" "vnet" {
  location            = azurerm_resource_group.az_res_gr.location
  name                = var.vnet_name
  resource_group_name = azurerm_resource_group.az_res_gr.name
  address_space       = var.vnet_addr
}

# resource "azurerm_subnet" "pub_sub_westus2_lb" {
#   name                 = "pub_sub_westus2_lb"
#   resource_group_name  = azurerm_resource_group.az_res_gr.name
#   virtual_network_name = azurerm_virtual_network.vnet_westus2.name
#   address_prefixes     = var.pub_subnet
# }

resource "azurerm_subnet" "priv_subnet_app" {
  name                            = var.priv_subnet_app_name
  resource_group_name             = azurerm_resource_group.az_res_gr.name
  virtual_network_name            = azurerm_virtual_network.vnet.name
  address_prefixes                = var.priv_subnet_app
  default_outbound_access_enabled = false
}

resource "azurerm_subnet" "priv_subnet_db" {
  name                                          = var.priv_subnet_db_name
  resource_group_name                           = azurerm_resource_group.az_res_gr.name
  virtual_network_name                          = azurerm_virtual_network.vnet.name
  address_prefixes                              = var.priv_subnet_db
  default_outbound_access_enabled               = false
  private_link_service_network_policies_enabled = true

  delegation {
    name = "fs"
    service_delegation {
      name = "Microsoft.DBforPostgreSQL/flexibleServers"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
      ]
    }
  }
}

# resource "azurerm_route_table" "pub_rt_westus2_lb" {
#   location            = azurerm_resource_group.az_res_gr.location
#   name                = "pub_rt_westus2_lb"
#   resource_group_name = azurerm_resource_group.az_res_gr.name
#
#   route {
#     name           = "external"
#     address_prefix = "0.0.0.0/0"
#     next_hop_type  = var.pub_rt_hop_type # Internet
#   }
# }

resource "azurerm_route_table" "priv_rt_app" {
  location            = azurerm_resource_group.az_res_gr.location
  name                = var.priv_rt_app_name
  resource_group_name = azurerm_resource_group.az_res_gr.name
}

resource "azurerm_route_table" "priv_rt_db" {
  location            = azurerm_resource_group.az_res_gr.location
  name                = var.priv_rt_db_name
  resource_group_name = azurerm_resource_group.az_res_gr.name
}

# resource "azurerm_subnet_route_table_association" "pub" {
#   route_table_id = azurerm_route_table.pub_rt_westus2_lb.id
#   subnet_id      = azurerm_subnet.pub_sub_westus2_lb.id
# }

resource "azurerm_subnet_route_table_association" "priv_app" {
  route_table_id = azurerm_route_table.priv_rt_app.id
  subnet_id      = azurerm_subnet.priv_subnet_app.id
}

resource "azurerm_subnet_route_table_association" "priv_db" {
  route_table_id = azurerm_route_table.priv_rt_db.id
  subnet_id      = azurerm_subnet.priv_subnet_db.id
}

resource "azurerm_public_ip" "static_ip" {
  name                = var.pub_static_ip
  location            = azurerm_resource_group.az_res_gr.location
  resource_group_name = azurerm_resource_group.az_res_gr.name
  allocation_method   = "Static"
  sku                 = "Standard"
}