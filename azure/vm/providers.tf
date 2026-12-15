terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
      # AzureRM 5 replaced the subnet service_endpoints argument with service_endpoint blocks.
      version = "< 5.0"
    }
  }
}
