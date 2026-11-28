output "static_ip_id" {
  value = azurerm_public_ip.static_ip.id
}

output "lb_addr_pool_id" {
  value = azurerm_lb_backend_address_pool.lb_addr_pool.id
}