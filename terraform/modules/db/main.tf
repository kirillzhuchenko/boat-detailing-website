terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 5.14.0"
    }
  }
}

resource "random_string" "db_suffix" {
  length  = 6
  special = false
  upper   = false
}

resource "azurerm_subnet" "priv_subnet_db" {
  name                                          = "priv_subnet_db"
  resource_group_name                           = var.resource_group_name
  virtual_network_name                          = var.azurerm_virtual_network_name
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
  virtual_network_id  = var.azurerm_virtual_network_id
}

# Create database
resource "azurerm_postgresql_flexible_server" "db_server" {
  location                      = var.location
  name                          = "bw-db-${random_string.db_suffix.result}"
  resource_group_name           = var.resource_group_name
  version                       = var.db_version
  delegated_subnet_id           = azurerm_subnet.priv_subnet_db.id
  private_dns_zone_id           = azurerm_private_dns_zone.priv_dns_zone.id
  public_network_access_enabled = false
  administrator_login           = var.db_login
  administrator_password        = var.db_pass
  zone                          = "1"
  backup_retention_days         = 14
  create_mode                   = var.db_create_mode
  sku_name                      = var.db_sku_name
  storage_type                  = var.db_storage_type
  storage_mb                    = var.db_storage_mb
  storage_tier                  = var.db_storage_tier
  auto_grow_enabled             = false

  lifecycle {
    ignore_changes = [zone]
  }
  depends_on = [azurerm_private_dns_zone_virtual_network_link.priv_dns_zone_vnet]
}

resource "azurerm_postgresql_flexible_server_database" "db" {
  name      = var.db_name
  server_id = azurerm_postgresql_flexible_server.db_server.id
}