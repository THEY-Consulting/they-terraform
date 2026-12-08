mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id = "11111111-1111-1111-1111-111111111111"
      object_id = "22222222-2222-2222-2222-222222222222"
    }
  }
}

mock_provider "azuread" {
  mock_data "azuread_user" {
    defaults = {
      user_principal_name = "developer@example.com"
    }
  }
}

run "entra_example_without_inputs" {
  command = plan

  assert {
    condition = (
      module.postgresql.admin_username == null &&
      module.postgresql.db_connection_string == null &&
      azurerm_postgresql_flexible_server_active_directory_administrator.current_user.principal_type == "User" &&
      azurerm_postgresql_flexible_server_active_directory_administrator.current_user.principal_name == "developer@example.com" &&
      azurerm_postgresql_flexible_server_active_directory_administrator.current_user.object_id == data.azurerm_client_config.current.object_id
    )
    error_message = "The example must use the signed-in user as Entra administrator without requiring input."
  }
}

run "entra_only_with_customer_managed_key" {
  command = plan

  module {
    source = "../../../azure/database/postgresql-flexible"
  }

  variables {
    server_name                   = "test-postgresql-entra"
    resource_group_name           = "test-rg"
    location                      = "North Europe"
    active_directory_auth_enabled = true
    password_auth_enabled         = false
    customer_managed_key = {
      key_vault_key_id          = "https://example.vault.azure.net/keys/postgresql/00000000000000000000000000000001"
      user_assigned_identity_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/test-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/test-key-reader"
    }
  }

  assert {
    condition = (
      azurerm_postgresql_flexible_server.main.authentication[0].active_directory_auth_enabled &&
      !azurerm_postgresql_flexible_server.main.authentication[0].password_auth_enabled &&
      azurerm_postgresql_flexible_server.main.authentication[0].tenant_id == "11111111-1111-1111-1111-111111111111" &&
      azurerm_postgresql_flexible_server.main.administrator_password == null
    )
    error_message = "The server must use Entra-only authentication in the provider tenant without a local password."
  }

  assert {
    condition = (
      azurerm_postgresql_flexible_server.main.customer_managed_key[0].key_vault_key_id == var.customer_managed_key.key_vault_key_id &&
      azurerm_postgresql_flexible_server.main.customer_managed_key[0].primary_user_assigned_identity_id == var.customer_managed_key.user_assigned_identity_id &&
      contains(azurerm_postgresql_flexible_server.main.identity[0].identity_ids, var.customer_managed_key.user_assigned_identity_id)
    )
    error_message = "The server must use the supplied key and attach the identity that can access it."
  }
}

run "existing_password_defaults" {
  command = plan

  module {
    source = "../../../azure/database/postgresql-flexible"
  }

  variables {
    server_name         = "test-postgresql-password"
    resource_group_name = "test-rg"
    location            = "North Europe"
    admin_password      = "Example-Password123!"
  }

  assert {
    condition = (
      azurerm_postgresql_flexible_server.main.authentication[0].password_auth_enabled &&
      !azurerm_postgresql_flexible_server.main.authentication[0].active_directory_auth_enabled &&
      azurerm_postgresql_flexible_server.main.administrator_login == "psql" &&
      azurerm_postgresql_flexible_server.main.administrator_password == var.admin_password &&
      length(azurerm_postgresql_flexible_server.main.customer_managed_key) == 0
    )
    error_message = "Existing callers must retain password authentication, the default psql user and service-managed encryption."
  }
}
