variable "name" {
  description = "Name of the vm."
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group in which to create the resources."
  type        = string
}

variable "vm_hostname" {
  description = "The host name of the VM."
  type        = string
  default     = null
}

variable "vm_os" {
  description = "The OS to use for the VM. Valid values are 'linux' or 'windows'."
  type        = string
  default     = "linux"
}

variable "vm_size" {
  description = "The size of the VM to create."
  type        = string
  default     = "Standard_B2s"
}

variable "vm_username" {
  description = "The username for the VM admin user."
  type        = string
  default     = "they"
}

variable "vm_password" {
  description = "The password of the VM admin user."
  type        = string
  sensitive   = true
}

variable "vm_public_ssh_key" {
  description = "Public SSH key to use for the VM."
  type        = string
  default     = null
}

variable "assign_system_identity" {
  description = "Enable a system-assigned managed identity on the VM."
  type        = bool
  default     = false
  nullable    = false
}

variable "custom_data" {
  description = "The custom data to setup the VM."
  type        = string
  default     = null
}

variable "vm_image" {
  description = "The image to use for the VM. Set `plan` for Marketplace images that require purchase-plan information (e.g. FreeBSD)."
  type = object({
    publisher = optional(string, "Canonical")
    offer     = optional(string, "0001-com-ubuntu-server-jammy")
    sku       = optional(string, "22_04-lts-gen2")
    version   = optional(string, "latest")
    plan = optional(object({
      name      = string
      product   = string
      publisher = string
    }), null)
  })
  default = {}
}

variable "network" {
  description = "The network config to use for the VM."
  type = object({
    preexisting_name = optional(string, null)
    address_space    = optional(list(string), ["10.0.0.0/16"])
  })
  default = {}
}

variable "subnet_address_prefix" {
  description = "The address prefix to use for the subnet."
  type        = string
  default     = "10.0.0.0/24"
}

variable "subnet_service_endpoints" {
  description = "Azure service endpoints to enable on the VM subnet, such as Microsoft.KeyVault."
  type        = set(string)
  default     = []
}

variable "routes" {
  description = "The routes to use for the VM."
  type = list(object({
    name           = string
    address_prefix = string
    next_hop_type  = string
  }))
  default = [{
    name           = "all_traffic"
    address_prefix = "0.0.0.0/0"
    next_hop_type  = "Internet"
  }]
}

variable "public_ip" {
  description = "Create a static public IP for the VM unless existing_public_ip is supplied."
  type        = bool
  default     = false
}

variable "existing_public_ip" {
  description = "An independently managed public IP to attach to the VM. Takes precedence over public_ip; this module will not create or delete the supplied IP."
  type = object({
    id         = string
    ip_address = string
  })
  default = null
}

variable "allow_ssh" {
  description = "Allow SSH access to the VM."
  type        = bool
  default     = false
}

variable "allow_rdp" {
  description = "Allow RDP access to the VM."
  type        = bool
  default     = false
}

variable "security_rules" {
  description = "The security rules to use for the VM."
  type = list(object({
    name                   = string
    description            = optional(string, "")
    direction              = optional(string, "Inbound")
    access                 = optional(string, "Allow")
    priority               = number
    protocol               = optional(string, "Tcp")
    source_port_range      = optional(string, "*")
    source_address_prefix  = optional(string, "*")
    destination_port_range = string
  }))
  default = []
}

variable "tags" {
  description = "Tags for the resources."
  type        = map(string)
  default     = {}
}
