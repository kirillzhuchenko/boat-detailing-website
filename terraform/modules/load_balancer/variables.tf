variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "app_port" {
  default = "5000"
  type = string
}

variable "def_protocol" {
  default = "Tcp"
}

variable "static_ip_name" {
  type = string
}