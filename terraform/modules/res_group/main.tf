terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 5.14.0"
    }
  }
}



resource "azurerm_resource_group" "az_res_gr" {
  location = var.location
  name     = var.resource_group_name
}