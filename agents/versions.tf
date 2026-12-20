terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.14"
    }
  }

  backend "azurerm" {
    key              = "agents.tfstate"
    use_azuread_auth = true
  }
}

provider "azapi" {}
