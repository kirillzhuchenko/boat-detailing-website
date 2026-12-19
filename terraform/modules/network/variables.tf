variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "vnet_addr" {
  default = ["10.0.0.0/16"]
}

variable "pub_subnet_jump" {
  default = ["10.0.4.0/28"]
}

variable "priv_subnet_app" {
  default = ["10.0.2.0/24"]
}

variable "priv_subnet_db" {
  default = ["10.0.3.0/24"]
}

variable "nat_gateway_subnet" {
  default = ["10.0.1.0/28"]
}

variable "priv_dns_zone" {
  type      = string
  sensitive = true
}

variable "db_port" {
  type    = string
  default = "5432"
}

variable "app_port" {
  type = string
  default = "80"
}

variable "def_protocol" {
  default = "Tcp"
}

variable "vnet_name" {
  type = string
}

variable "admin_pub_ip" {
  default = "73.254.141.118"
}