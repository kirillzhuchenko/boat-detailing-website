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

# Create database
resource "azurerm_postgresql_flexible_server" "db_server" {
  location                      = var.location
  name                          = "bw-db-${random_string.db_suffix.result}"
  resource_group_name           = var.resource_group_name
  version                       = var.db_version
  delegated_subnet_id           = var.delegated_subnet_id
  private_dns_zone_id           = var.private_dns_zone_id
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
}

resource "azurerm_postgresql_flexible_server_database" "db" {
  name      = var.db_name
  server_id = azurerm_postgresql_flexible_server.db_server.id
}