output "jump_host_ip_address" {
  value = azurerm_public_ip.static_ip.ip_address
}