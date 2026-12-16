variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "azurerm_virtual_network_name" {
  type = string
}

variable "gateway_subnet" {
  type = list(string)
}

variable "priv_subnet_app_id" {
  type = string
}