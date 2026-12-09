resource "azapi_update_resource" "defender" {
  count = var.defender_enabled == null ? 0 : 1

  type      = "Microsoft.DBforPostgreSQL/flexibleServers/advancedThreatProtectionSettings@2025-08-01"
  parent_id = azurerm_postgresql_flexible_server.main.id
  name      = "Default"
  body = {
    properties = {
      state = var.defender_enabled ? "Enabled" : "Disabled"
    }
  }
}
