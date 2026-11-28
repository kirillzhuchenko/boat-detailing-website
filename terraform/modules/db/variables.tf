variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "priv_dns_zone" {
  default = "bw.postgres.database.azure.com"
}

variable "azurerm_virtual_network_id" {
  type = string
}

variable "db_version" {
  default = "18"
}

variable "db_login" {
  type      = string
  sensitive = true
}

variable "db_pass" {
  type      = string
  sensitive = true
}

variable "db_name" {
  type    = string
  default = "bluewater"
}

variable "db_server_name" { # keep until figure out if random name is worse
  type    = string
  default = "db-server"
}

variable "db_sku_name" {
  type    = string
  default = "B_Standard_B2s"
}

variable "db_storage_mb" {
  type    = string
  default = 32768
}

variable "db_storage_tier" {
  type    = string
  default = "P4"
}

variable "db_storage_type" {
  type    = string
  default = "Premium_LRS"
}

variable "db_create_mode" {
  default = "Default"
}

variable "priv_subnet_db" {
  default = ["10.0.3.0/24"]
}

variable "pub_rt_hop_type" {
  default = "Internet"
}

variable "def_protocol" {
  default = "Tcp"
}

variable "db_port" {
  type    = string
  default = 5432
}

variable "priv_subnet_app" {
  type = list(string)
}

variable "azurerm_virtual_network_name" {
  type = string
}