terraform {
  required_providers {
    azapi = {
      source = "Azure/azapi"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.58"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.0"
    }
  }

  backend "s3" {
    bucket         = "they-terraform-examples-tfstate"
    encrypt        = true
    dynamodb_table = "they-terraform-examples-tfstate-lock"
    key            = "postgresql-flexible-server-entra/terraform.tfstate"
    region         = "eu-central-1"
  }

  required_version = "1.7.5"
}

provider "azuread" {
  tenant_id = data.azurerm_client_config.current.tenant_id
}

provider "azurerm" {
  features {}

  resource_provider_registrations = "none" # In case we don't have enough permissions to register all providers

  subscription_id = var.subscription_id
}

variable "subscription_id" {
  description = "The subscription ID to use for the Azure provider"
  type        = string
  default     = null
}
