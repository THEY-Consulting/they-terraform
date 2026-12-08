output "db_connection_string" {
  description = "PostgreSQL URI with a password placeholder, or null when password authentication is disabled."
  # https://www.postgresql.org/docs/current/libpq-connect.html#LIBPQ-CONNSTRING-URIS
  value = var.password_auth_enabled ? "postgres://${azurerm_postgresql_flexible_server.main.administrator_login}:ReplaceThisWithThePassword@${azurerm_postgresql_flexible_server.main.fqdn}:5432/${var.database_name != null ? var.database_name : "postgres"}" : null
}

output "server_id" {
  description = "ID of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.main.id
}

output "server_fqdn" {
  description = "FQDN of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.main.fqdn
}

output "admin_username" {
  description = "Local administrator username, or null when password authentication is disabled."
  value       = var.password_auth_enabled ? azurerm_postgresql_flexible_server.main.administrator_login : null
}

output "backup_integrity_job_id" {
  description = "ID of the scheduled backup-integrity Container Apps Job, or null when disabled."
  value       = var.enable_backup_integrity_check ? module.backup_integrity_job[0].jobs["backup-integrity"].id : null
}

output "backup_integrity_log_analytics_workspace_id" {
  description = "Log Analytics workspace containing backup-integrity job logs, or null when disabled."
  value       = var.enable_backup_integrity_check ? module.backup_integrity_job[0].log_analytics_workspace_id : null
}

output "backup_integrity_failed_alert_id" {
  description = "Azure Monitor alert rule for failed backup-integrity checks, or null when disabled."
  value       = var.enable_backup_integrity_check ? azurerm_monitor_scheduled_query_rules_alert_v2.backup_integrity_failed[0].id : null
}
