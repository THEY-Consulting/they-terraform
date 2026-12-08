data "azurerm_client_config" "current" {}

data "azuread_user" "current" {
  object_id = data.azurerm_client_config.current.object_id
}

locals {
  server_name         = "they-${terraform.workspace}-pgsql-entra"
  resource_group_name = "they-dev"
}

module "postgresql" {
  source = "../../../azure/database/postgresql-flexible"

  server_name                   = local.server_name
  resource_group_name           = local.resource_group_name
  location                      = "North Europe"
  database_name                 = "example"
  active_directory_auth_enabled = true
  password_auth_enabled         = false
  allow_azure_services          = false
  allow_all                     = true
}

resource "azurerm_postgresql_flexible_server_active_directory_administrator" "current_user" {
  server_name         = local.server_name
  resource_group_name = local.resource_group_name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  object_id           = data.azuread_user.current.object_id
  principal_name      = data.azuread_user.current.user_principal_name
  principal_type      = "User"

  depends_on = [module.postgresql]
}

output "server_fqdn" {
  value = module.postgresql.server_fqdn
}

output "admin_login" {
  value = azurerm_postgresql_flexible_server_active_directory_administrator.current_user.principal_name
}
