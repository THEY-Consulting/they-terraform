resource "azurerm_postgresql_flexible_server" "main" {
  name                   = var.server_name
  resource_group_name    = var.resource_group_name
  location               = var.location
  version                = var.postgres_version
  administrator_login    = var.password_auth_enabled ? var.admin_username : null
  administrator_password = var.password_auth_enabled ? var.admin_password : null

  authentication {
    active_directory_auth_enabled = var.active_directory_auth_enabled
    password_auth_enabled         = var.password_auth_enabled
    tenant_id                     = var.active_directory_auth_enabled ? data.azurerm_client_config.current.tenant_id : null
  }

  dynamic "identity" {
    for_each = var.customer_managed_key[*]
    content {
      type         = "UserAssigned"
      identity_ids = [identity.value.user_assigned_identity_id]
    }
  }

  dynamic "customer_managed_key" {
    for_each = var.customer_managed_key[*]
    content {
      key_vault_key_id                  = customer_managed_key.value.key_vault_key_id
      primary_user_assigned_identity_id = customer_managed_key.value.user_assigned_identity_id
    }
  }

  sku_name          = var.sku_name
  storage_mb        = var.storage_mb
  storage_tier      = var.storage_tier
  auto_grow_enabled = var.auto_grow_enabled

  dynamic "maintenance_window" {
    for_each = var.maintenance_window != null ? [var.maintenance_window] : []
    content {
      day_of_week  = maintenance_window.value.day_of_week
      start_hour   = maintenance_window.value.start_hour
      start_minute = maintenance_window.value.start_minute
    }
  }

  zone = var.zone
  dynamic "high_availability" {
    for_each = var.high_availability != null ? [var.high_availability] : []
    content {
      mode                      = high_availability.value.mode
      standby_availability_zone = high_availability.value.standby_availability_zone
    }
  }

  backup_retention_days = var.backup_retention_days

  public_network_access_enabled = var.enable_public_network_access

  lifecycle {
    precondition {
      condition     = var.active_directory_auth_enabled || var.password_auth_enabled
      error_message = "Enable Microsoft Entra authentication, password authentication, or both."
    }

    precondition {
      condition     = !var.password_auth_enabled || (var.admin_username != null && var.admin_password != null)
      error_message = "Password authentication requires admin_username and admin_password."
    }

    ignore_changes = [
      version,
      zone,
      high_availability.0.standby_availability_zone,
      storage_mb,        # Creation-time only - managed in Azure after creation
      auto_grow_enabled, # Creation-time only - managed in Azure after creation
    ]
  }
  tags = var.tags
}

resource "azurerm_postgresql_flexible_server_configuration" "this" {
  for_each = { for cfg in var.pgsql_server_configurations : cfg.name => cfg }

  name      = each.value.name
  server_id = azurerm_postgresql_flexible_server.main.id
  value     = each.value.value
}
