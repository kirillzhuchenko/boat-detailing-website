terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 5.14.0"
    }
  }
}



# Azure Virtual Network
resource "azurerm_virtual_network" "vnet" {
  location            = var.location
  name                = var.vnet_name
  resource_group_name = var.resource_group_name
  address_space       = var.vnet_addr
}

# resource "azurerm_subnet" "pub_sub_westus2_lb" {
#   name                 = "pub_sub_westus2_lb"
#   resource_group_name  = var.resource_group_name
#   virtual_network_name = azurerm_virtual_network.vnet_westus2.name
#   address_prefixes     = var.pub_subnet
# }

resource "azurerm_subnet" "priv_subnet_app" {
  name                            = "priv_subnet_app"
  resource_group_name             = var.resource_group_name
  virtual_network_name            = azurerm_virtual_network.vnet.name
  address_prefixes                = var.priv_subnet_app
  default_outbound_access_enabled = false
}


# resource "azurerm_route_table" "pub_rt_westus2_lb" {
#   location            = var.location
#   name                = "pub_rt_westus2_lb"
#   resource_group_name = var.resource_group_name
#
#   route {
#     name           = "external"
#     address_prefix = "0.0.0.0/0"
#     next_hop_type  = var.pub_rt_hop_type # Internet
#   }
# }

resource "azurerm_route_table" "priv_rt_app" {
  location            = var.location
  name                = "priv_rt_app"
  resource_group_name = var.resource_group_name
}

# resource "azurerm_subnet_route_table_association" "pub" {
#   route_table_id = azurerm_route_table.pub_rt_westus2_lb.id
#   subnet_id      = azurerm_subnet.pub_sub_westus2_lb.id
# }

resource "azurerm_subnet_route_table_association" "priv_app" {
  route_table_id = azurerm_route_table.priv_rt_app.id
  subnet_id      = azurerm_subnet.priv_subnet_app.id
}





# Network Security Group
# resource "azurerm_network_security_group" "pub_sgr_westus2_lb" {
#   location            = var.location
#   name                = "pub_sgr_westus2_lb"
#   resource_group_name = var.resource_group_name
#
#   security_rule {
#     name                       = "allow_inbound_traffic"
#     priority                   = 100
#     direction                  = "Inbound"
#     access                     = "Allow"
#     protocol                   = var.def_protocol
#     source_port_range          = "*"
#     destination_port_ranges     = ["80", "443", "8080"] # LB port. Prob will have to use 443 and 80 redirect to 443
#     source_address_prefix      = "Internet"
#     destination_address_prefix = "*"
#   }
# }

resource "azurerm_network_security_group" "priv_sgr_app" {
  location            = var.location
  name                = "priv_sgr_app"
  resource_group_name = var.resource_group_name

  # Allow only the public subnet to reach the app port
  security_rule {
    name                       = "allow_lb_probe"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = var.def_protocol
    source_port_range          = "*"
    destination_port_range     = var.app_port # app port
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "allow_app_from_internet"
    priority                   = 150
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = var.app_port
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  # Block everything else from the internet
  security_rule {
    name                       = "deny_inbound_traffic"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  # Block direct outbound to the internet
  security_rule {
    name                       = "deny_outbound_traffic"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "Internet"
  }
  # To access Vault or DB, set private endpoints
}



resource "azurerm_subnet_network_security_group_association" "priv_app" {
  network_security_group_id = azurerm_network_security_group.priv_sgr_app.id
  subnet_id                 = azurerm_subnet.priv_subnet_app.id
}


# resource "azurerm_subnet_network_security_group_association" "pub_lb" {
#   network_security_group_id = azurerm_network_security_group.pub_sgr_westus2_lb.id
#   subnet_id                 = azurerm_subnet.pub_sub_westus2_lb.id
# }
#

resource "azurerm_subnet" "priv_subnet_db" {
  name                                          = "priv_subnet_db"
  resource_group_name                           = var.resource_group_name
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

resource "azurerm_route_table" "priv_rt_db" {
  location            = var.location
  name                = "priv_rt_db"
  resource_group_name = var.resource_group_name
}

resource "azurerm_subnet_route_table_association" "priv_db" {
  route_table_id = azurerm_route_table.priv_rt_db.id
  subnet_id      = azurerm_subnet.priv_subnet_db.id
}

resource "azurerm_network_security_group" "priv_sgr_db" {
  location            = var.location
  name                = "priv_sgr_db"
  resource_group_name = var.resource_group_name

  # Allow only the private subnet from app to reach the db port
  security_rule {
    name                       = "allow_priv_subnet_app_to_db"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = var.def_protocol
    source_port_range          = "*"
    destination_port_range     = var.db_port # db port
    source_address_prefixes    = var.priv_subnet_app
    destination_address_prefix = "VirtualNetwork"
  }

  # Block everything else from the VNet
  security_rule {
    name                       = "deny_inbound_traffic"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # Block direct outbound to the internet
  security_rule {
    name                       = "deny_outbound_traffic"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "Internet"
  }
}

resource "azurerm_subnet_network_security_group_association" "priv_db" {
  network_security_group_id = azurerm_network_security_group.priv_sgr_db.id
  subnet_id                 = azurerm_subnet.priv_subnet_db.id
}


# Add DB private DNS
resource "azurerm_private_dns_zone" "priv_dns_zone" {
  name                = var.priv_dns_zone
  resource_group_name = var.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "priv_dns_zone_vnet" {
  name                = "priv_dns_zone_vnet"
  private_dns_zone_id = azurerm_private_dns_zone.priv_dns_zone.id
  virtual_network_id  = azurerm_virtual_network.vnet.id
}