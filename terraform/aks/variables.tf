# variables.tf
variable "tenant_id" {
  description = "Tenant ID"
  type        = string
}

variable "subscription_id" {
  description = "Subscription ID"
  type        = string
}

variable "subscription_id_dew" {
  description = "Subscription ID region DEW"
  type        = string
}

variable "tags" {
  description = "A map of tags to assign to the resources"
  type        = map(string)
  default     = {}
}

variable "location" {
  description = "The location where the resources will be created"
  type        = string
}

variable "rg_name" {
  description = "The rg name (unfortunately not dynamicaly due to legacy)"
  type        = string
}

variable "vnet_address_space" {
  description = "A list of ip address network spaces"
  type        = list(string)
}

variable "vnet" {
  description = "VNET for AKS resources"
  type        = string
}

variable "sn_nodes" {
  description = "SN for AKS nodes"
  type        = string
}

variable "sn_backup" {
  description = "SN for AKS backup"
  type        = string
}

variable "subnet_address_nodes" {
  description = "A list of ip address network spaces"
  type        = list(string)
}

variable "vwan_hub" {
  description = "Name of the connected vhub"
  type        = string
}

variable "vnet_connection_name" {
  description = "Name of the connection to the vhub"
  type        = string
}

variable "aks_cluster_name" {
  description = "The name of the AKS cluster"
  type        = string
}

variable "storage_acc_name" {
  description = "Name of the storage account"
  type        = string
}

variable "subnet_address_backup" {
  description = "A list of ip address network spaces"
  type        = list(string)
}

# Variable for VM Info
variable "nodepools" {
  type = list(object({
    name                 = string
    mode                 = string
    auto_scaling_enabled = bool
    min_count            = number
    max_count            = number
    zones                = list(string)
    vm_size              = string
    os_disk_size_gb      = number
    os_disk_type         = string
    node_taints          = list(string)
  }))
}

variable "private_endpoints" {
  type = list(object({
    name                    = string
    nic_name                = string
    service_connection_name = string
    subresources            = list(string)
  }))
}

# Storage Account
variable "public_network_access_enabled" {
  description = "Storage Account Setting"
  type        = bool
}

# Backup Vault
variable "backup_vault" {
  description = "Backup Vault name"
  type        = string
}

# Monitoring
variable "frequency" {
  description = "How often"
  type        = string
}

variable "window_size" {
  description = "timeframe watched"
  type        = string
}

variable "alert_action_group_ids" {
  description = "The list of Action Group resource IDs to hook to every metric alert"
  type        = list(string)
}

variable "storage_accounts" {
  description = "List of storage accounts to create"
  type = list(object({
    name                            = string
    account_kind                    = optional(string, "StorageV2")
    account_tier                    = string
    account_replication_type        = string
    enable_hns                      = optional(bool, false) # Hierarchical namespace (Data Lake)
    access_tier                     = optional(string, "Hot")
    allow_blob_public_access        = optional(bool, false)
    blob_soft_delete_retention      = optional(number, 7) # Days
    container_soft_delete_retention = optional(number, 7) # Days
    enable_versioning               = optional(bool, false)
    enable_change_feed              = optional(bool, false)
    enable_nfs_v3                   = optional(bool, false)
    enable_sftp                     = optional(bool, false)
    enable_large_file_share         = optional(bool, false)
    soft_delete_retention_file      = optional(number, 7) # Days for file share soft delete
    require_secure_transfer         = optional(bool, true)
    storage_account_key_access      = optional(bool, true)
    min_tls_version                 = optional(string, "TLS1_2")
    infrastructure_encryption       = optional(bool, false)
    network_rules = optional(object({
      default_action = optional(string, "Allow")
      bypass         = optional(list(string), ["AzureServices"])
      }), {
      default_action = "Allow"
      bypass         = ["AzureServices"]
    })
    tags = optional(map(string), {})
  }))
  default = []
}
