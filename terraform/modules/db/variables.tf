variable "resource_group_name" {
  type = string
}

variable "location" {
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
  default = "GP_Standard_D4ads_v5"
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

variable "pub_rt_hop_type" {
  default = "Internet"
}

variable "def_protocol" {
  default = "Tcp"
}

variable "delegated_subnet_id" {
  type = string
}
variable "private_dns_zone_id" {
  type = string
}