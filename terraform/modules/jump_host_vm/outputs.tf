output "jump_host_ip_address" {
  value = azurerm_public_ip.static_ip.ip_address
}

output "jump_host_private_ip" {
  value = azurerm_network_interface.jump_net_interface.private_ip_address
}