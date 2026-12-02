variable "name" {
  description = "Name of the storage container."
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group in which to create the resources."
  type        = string
}

variable "location" {
  description = "The Azure region where the resources should be created."
  type        = string
}

variable "container_access_type" {
  description = "The access type for the container. Possible values are 'blob', 'container', or 'private'."
  type        = string
  default     = "private"

  validation {
    condition     = contains(["blob", "container", "private"], var.container_access_type)
    error_message = "The container_access_type value must be one of 'blob', 'container', or 'private'."
  }
}

variable "delete_previous_versions_after_days" {
  description = "Delete previous blob versions in this container when their age in days exceeds this value. Applies to module-managed storage accounts."
  type        = number
  default     = null

  validation {
    condition = var.delete_previous_versions_after_days == null ? true : (
      floor(var.delete_previous_versions_after_days) == var.delete_previous_versions_after_days &&
      var.delete_previous_versions_after_days >= 0 && var.delete_previous_versions_after_days <= 99999
    )
    error_message = "Use a whole number from 0 to 99999, or null to disable cleanup."
  }
}

variable "metadata" {
  description = "A mapping of metadata to assign to the storage container."
  type        = map(string)
  default     = {}
}

variable "storage_account" {
  description = "The storage account configuration."
  type = object({
    preexisting_name                = optional(string, null)
    preexisting_resource_group_name = optional(string, null)
    name                            = optional(string, null)
    tier                            = optional(string, "Standard")
    replication_type                = optional(string, "LRS")
    kind                            = optional(string, "StorageV2")
    access_tier                     = optional(string, "Hot")
    is_hns_enabled                  = optional(bool, false)
    https_traffic_only_enabled      = optional(bool, true)
    allow_nested_items_to_be_public = optional(bool, true)
    shared_access_key_enabled       = optional(bool, true)
    min_tls_version                 = optional(string, "TLS1_2")
    blob_properties = optional(object({
      versioning_enabled = optional(bool)
      delete_retention_policy = optional(object({
        days = optional(number, 7)
      }))
      container_delete_retention_policy = optional(object({
        days = optional(number, 7)
      }))
    }))
    customer_managed_key = optional(object({
      key_vault_key_id          = string
      user_assigned_identity_id = string
    }))
    cors_rules = optional(list(object({
      allowed_headers    = list(string)
      allowed_methods    = list(string)
      allowed_origins    = list(string)
      exposed_headers    = list(string)
      max_age_in_seconds = number
    })), null)
  })
  default = {}

  validation {
    condition     = var.storage_account.preexisting_name == null || var.storage_account.customer_managed_key == null
    error_message = "Configure the customer-managed key on the existing storage account when using preexisting_name."
  }
}

variable "enable_static_website" {
  description = "Enable or disable the static website feature for the storage account."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags for the resources."
  type        = map(string)
  default     = {}
}
