locals {
  vm_id       = var.vm_os == "windows" ? azurerm_windows_virtual_machine.main[0].id : azurerm_linux_virtual_machine.main[0].id
  vm_identity = var.vm_os == "windows" ? azurerm_windows_virtual_machine.main[0].identity : azurerm_linux_virtual_machine.main[0].identity
}

output "public_ip" {
  value = var.existing_public_ip != null ? var.existing_public_ip.ip_address : (var.public_ip ? azurerm_public_ip.pip[0].ip_address : null)
}

output "network_name" {
  value = data.azurerm_virtual_network.main.name
}

output "subnet_id" {
  value = azurerm_subnet.internal.id
}

output "network_security_group_id" {
  value = azurerm_network_security_group.main.id
}

output "vm_username" {
  value = var.vm_username
}

output "vm_id" {
  value = local.vm_id
}

output "identity_principal_id" {
  description = "Principal ID of the VM's system-assigned managed identity, or null when disabled."
  value       = one(local.vm_identity[*].principal_id)
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace used for VM diagnostics."
  value       = azurerm_log_analytics_workspace.analytics_workspace.id
}

output "nsg_name" {
  value = azurerm_network_security_group.main.name
}
