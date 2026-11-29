terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

# Las credenciales NO van en este archivo: el provider las toma de las variables
# de entorno ARM_SUBSCRIPTION_ID, ARM_CLIENT_ID, ARM_CLIENT_SECRET y ARM_TENANT_ID.
provider "azurerm" {
  features {}
}

# 1. Grupo de recursos
resource "azurerm_resource_group" "rg" {
  name     = "gr-ucb-formula1"
  location = var.location
}
