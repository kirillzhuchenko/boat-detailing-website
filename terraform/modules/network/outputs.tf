output "azurerm_virtual_network_id" {
  value = azurerm_virtual_network.vnet.id
}

output "priv_subnet_app" {
  value = azurerm_subnet.priv_subnet_app.address_prefixes
}

output "azurerm_virtual_network_name" {
  value = azurerm_virtual_network.vnet.name
}

output "db_subnet_id" {
  value = azurerm_subnet.priv_subnet_db.id
}

output "private_dns_zone_id" {
  value = azurerm_private_dns_zone_virtual_network_link.priv_dns_zone_vnet.private_dns_zone_id
}