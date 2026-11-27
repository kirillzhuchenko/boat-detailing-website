variable "resource_group_name" {
  type    = string
  default = "WestUS_2"
}

variable "location" {
  type    = string
  default = "westus2"
}

variable "vnet_name" {
  type    = string
  default = "vnet_westus2"
}

variable "vnet_addr" {
  default = ["10.0.0.0/16"]
}

variable "pub_subnet" {
  default = ["10.0.1.0/24"]
}

variable "priv_subnet_app" {
  default = ["10.0.2.0/24"]
}

variable "priv_subnet_db" {
  default = ["10.0.3.0/24"]
}

variable "pub_rt_hop_type" {
  default = "Internet"
}

variable "priv_subnet_app_name" {
  type    = string
  default = "priv_sub_westus2_app"
}

variable "priv_subnet_db_name" {
  type    = string
  default = "priv_sub_westus2_db"
}

variable "priv_rt_app_name" {
  type    = string
  default = "priv_rt_westus2_app"
}

variable "priv_rt_db_name" {
  type    = string
  default = "priv_rt_westus2_db"
}

variable "pub_static_ip" {
  type    = string
  default = "pub_static_ip"
}