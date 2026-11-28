output "azurerm_virtual_network_id" {
  value = azurerm_virtual_network.vnet.id
}

output "priv_subnet_app" {
  value = azurerm_subnet.priv_subnet_app.address_prefixes
}

output "azurerm_virtual_network_name" {
  value = azurerm_virtual_network.vnet.name
}