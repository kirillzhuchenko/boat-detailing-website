variable "db_login" {
  type      = string
  sensitive = true
}

variable "db_pass" {
  type      = string
  sensitive = true
}

variable "db_name" {
  default = "bluewater"
}

variable "priv_dns_zone" {
  default = "bw.postgres.database.azure.com"
}

variable "key_path" {
  type = string
}
