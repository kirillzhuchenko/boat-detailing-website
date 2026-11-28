variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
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

variable "app_port" {
  type = string
  default = "5000"
}

variable "def_protocol" {
  default = "Tcp"
}
