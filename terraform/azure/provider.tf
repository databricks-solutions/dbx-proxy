terraform {
  # variable validations referencing other variables require >= 1.9
  required_version = ">= 1.9"

  required_providers {
    random = {
      source = "hashicorp/random"
    }

    cloudinit = {
      source = "hashicorp/cloudinit"
    }

    azurerm = {
      source = "hashicorp/azurerm"
    }

    tls = {
      source = "hashicorp/tls"
    }
  }
}

provider "azurerm" {
  features {}
}
