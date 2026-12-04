variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "first_public_key" {
  type      = string
  sensitive = true
}

variable "username" {
  default = "adminuser"
}

variable "jump_size" {
  default = "Standard_D2lds_v7"
}

variable "vm_disk_caching" {
  default = "ReadWrite"
}

variable "jump_storage_type" {
  default = "Standard_LRS"
}

variable "jump_sir_publisher" {
  default = "canonical"
}

variable "jump_sir_sku" {
  default = "minimal"
}

variable "jump_sir_ver" {
  default = "26.10.202610110"
}

variable "jump_sir_offer" {
  default = "ubuntu-26_10"
}

variable "jump_ip_alloc" {
  default = "Dynamic"
}

variable "pub_subnet_jump_id" {
  type = string
}

variable "pub_subnet_jump" {
  type = list(string)
}