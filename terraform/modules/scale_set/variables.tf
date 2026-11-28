variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}


variable "username" {
  type    = string
  default = "adminuser"
}

variable "vm_cale_set_sku" {
  type    = string
  default = "Standard_D2alds_v7"
}

variable "vm_sir_publisher" {
  type    = string
  default = "canonical"
}

variable "vm_sir_sku" {
  type    = string
  default = "minimal"
}

variable "vm_sir_ver" {
  type    = string
  default = "26.10.202610110"
}

variable "vm_sir_offer" {
  type    = string
  default = "ubuntu-26_10"
}

variable "vm_disk_size" {
  type    = string
  default = 30
}

variable "vm_disk_caching" {
  type    = string
  default = "ReadWrite"
}

variable "vm_storage_type" {
  type    = string
  default = "StandardSSD_LRS"
}

variable "first_public_key" {
  type      = string
  sensitive = true
}

variable "priv_sgr_app_id" {
  type = string
}

variable "priv_subnet_app_id" {
  type = string
}

variable "lb_addr_pool_id" {
  type = string
}

variable "scale_set_name" {
  type = string
}