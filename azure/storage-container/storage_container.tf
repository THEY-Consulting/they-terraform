locals {
  storage_account_name = var.storage_account.preexisting_name != null ? var.storage_account.preexisting_name : azurerm_storage_account.storage_account[0].name
  storage_account_id   = var.storage_account.preexisting_name != null ? data.azurerm_storage_account.existing[0].id : azurerm_storage_account.storage_account[0].id
}

data "azurerm_storage_account" "existing" {
  count = var.storage_account.preexisting_name != null ? 1 : 0

  name                = var.storage_account.preexisting_name
  resource_group_name = var.storage_account.preexisting_resource_group_name != null ? var.storage_account.preexisting_resource_group_name : var.resource_group_name
}

resource "azurerm_storage_container" "container" {
  name                  = var.name
  storage_account_id    = local.storage_account_id
  container_access_type = var.container_access_type
  metadata              = var.metadata
}

resource "azurerm_storage_account" "storage_account" {
  count = var.storage_account.preexisting_name == null ? 1 : 0

  name                            = coalesce(var.storage_account.name, replace(var.name, "-", ""))
  resource_group_name             = var.resource_group_name
  location                        = var.location
  account_tier                    = var.storage_account.tier
  account_replication_type        = var.storage_account.replication_type
  account_kind                    = var.storage_account.kind
  access_tier                     = var.storage_account.access_tier
  is_hns_enabled                  = var.storage_account.is_hns_enabled
  https_traffic_only_enabled      = var.storage_account.https_traffic_only_enabled
  allow_nested_items_to_be_public = var.storage_account.allow_nested_items_to_be_public
  shared_access_key_enabled       = var.storage_account.shared_access_key_enabled
  min_tls_version                 = var.storage_account.min_tls_version

  dynamic "blob_properties" {
    for_each = var.storage_account.blob_properties[*]
    content {
      versioning_enabled = blob_properties.value.versioning_enabled

      dynamic "delete_retention_policy" {
        for_each = blob_properties.value.delete_retention_policy[*]
        content {
          days = delete_retention_policy.value.days
        }
      }

      dynamic "container_delete_retention_policy" {
        for_each = blob_properties.value.container_delete_retention_policy[*]
        content {
          days = container_delete_retention_policy.value.days
        }
      }
    }
  }

  dynamic "identity" {
    for_each = var.storage_account.customer_managed_key[*]
    content {
      type         = "UserAssigned"
      identity_ids = [identity.value.user_assigned_identity_id]
    }
  }

  dynamic "customer_managed_key" {
    for_each = var.storage_account.customer_managed_key[*]
    content {
      key_vault_key_id          = customer_managed_key.value.key_vault_key_id
      user_assigned_identity_id = customer_managed_key.value.user_assigned_identity_id
    }
  }

  tags = var.tags
}

resource "azurerm_storage_management_policy" "previous_versions" {
  count = var.delete_previous_versions_after_days == null ? 0 : 1

  storage_account_id = local.storage_account_id

  rule {
    name    = "deletePreviousVersions"
    enabled = true
    filters {
      blob_types   = ["blockBlob", "appendBlob"]
      prefix_match = ["${azurerm_storage_container.container.name}/"]
    }
    actions {
      version {
        delete_after_days_since_creation = var.delete_previous_versions_after_days
      }
    }
  }

  lifecycle {
    precondition {
      condition     = var.storage_account.preexisting_name == null
      error_message = "For an existing storage account, add the previous-version rule to its account-wide lifecycle policy."
    }
  }
}

resource "azurerm_storage_account_static_website" "static_website" {
  count = var.enable_static_website && var.storage_account.preexisting_name == null ? 1 : 0

  storage_account_id = azurerm_storage_account.storage_account[0].id
  #error_404_document = "customnotfound.html"
  index_document = "index.html"
}
