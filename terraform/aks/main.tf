# main.tf
# Define a resource group for AKS resources
resource "azurerm_resource_group" "aks" {
  name     = var.rg_name
  location = var.location
  tags     = var.tags
}

# Create a virtual network for the AKS cluster
resource "azurerm_virtual_network" "vnet" {
  name                = var.vnet
  location            = azurerm_resource_group.aks.location
  resource_group_name = azurerm_resource_group.aks.name
  tags                = var.tags
  address_space       = var.vnet_address_space
  dns_servers         = ["<DNS_SERVER_IP>"]
}

# Define a subnet for AKS nodes
resource "azurerm_subnet" "subnet_nodes" {
  name                              = var.sn_nodes
  address_prefixes                  = var.subnet_address_nodes
  resource_group_name               = azurerm_resource_group.aks.name
  virtual_network_name              = azurerm_virtual_network.vnet.name
  private_endpoint_network_policies = "Disabled" # disables network policy
}

# Define a subnet for backup services
resource "azurerm_subnet" "subnet_backup" {
  name                              = var.sn_backup
  address_prefixes                  = var.subnet_address_backup
  resource_group_name               = azurerm_resource_group.aks.name
  virtual_network_name              = azurerm_virtual_network.vnet.name
  private_endpoint_network_policies = "Disabled" # disables network policy
}

# Establish a virtual hub connection
resource "azurerm_virtual_hub_connection" "vhubc" {
  provider                  = azurerm.dew
  internet_security_enabled = true
  name                      = var.vnet_connection_name
  remote_virtual_network_id = azurerm_virtual_network.vnet.id
  virtual_hub_id            = local.vhub_ids[var.vwan_hub]
}

# Configure private endpoints
# lifecycle necesssary due to legacy stuff
resource "azurerm_private_endpoint" "priv-endpoint" {
  for_each                      = { for pe in var.private_endpoints : pe.name => pe }
  name                          = each.value.name
  location                      = azurerm_resource_group.aks.location
  resource_group_name           = azurerm_resource_group.aks.name
  tags                          = var.tags
  custom_network_interface_name = each.value.nic_name
  subnet_id                     = azurerm_subnet.subnet_backup.id

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = ["/subscriptions/44444444-4444-4444-4444-444444444444/resourceGroups/Global-Shared-Network-Resources-001/providers/Microsoft.Network/privateDnsZones/privatelink.blob.core.windows.net"]
  }
  private_service_connection {
    is_manual_connection           = false
    name                           = each.value.service_connection_name
    private_connection_resource_id = azurerm_storage_account.stor-acc.id
    subresource_names              = each.value.subresources
  }
  lifecycle {
    ignore_changes = [
      custom_network_interface_name,
      private_service_connection
    ]
  }

}

# Create a data protection backup vault
resource "azurerm_data_protection_backup_vault" "aks-bup" {
  name                = var.backup_vault
  location            = azurerm_resource_group.aks.location
  resource_group_name = azurerm_resource_group.aks.name
  datastore_type      = "VaultStore"
  redundancy          = "GeoRedundant"
  immutability        = "Disabled"
  identity {
    type = "SystemAssigned"
  }
  tags = var.tags
}

# Define a storage account
resource "azurerm_storage_account" "stor-acc" {
  name                             = var.storage_acc_name
  location                         = azurerm_resource_group.aks.location
  resource_group_name              = azurerm_resource_group.aks.name
  account_replication_type         = "RAGRS"
  account_tier                     = "Standard"
  allow_nested_items_to_be_public  = false
  cross_tenant_replication_enabled = false
  public_network_access_enabled    = var.public_network_access_enabled
  tags                             = var.tags

}

resource "azurerm_storage_account" "storage_accounts" {
  for_each = { for sa in var.storage_accounts : sa.name => sa }

  name                     = each.value.name
  resource_group_name      = azurerm_resource_group.aks.name
  location                 = azurerm_resource_group.aks.location
  account_kind             = each.value.account_kind
  account_tier             = each.value.account_tier
  account_replication_type = each.value.account_replication_type

  is_hns_enabled                    = each.value.enable_hns
  access_tier                       = each.value.access_tier
  nfsv3_enabled                     = each.value.enable_nfs_v3
  allow_nested_items_to_be_public   = each.value.allow_blob_public_access
  sftp_enabled                      = each.value.enable_sftp
  large_file_share_enabled          = each.value.enable_large_file_share
  shared_access_key_enabled         = each.value.storage_account_key_access
  min_tls_version                   = each.value.min_tls_version
  https_traffic_only_enabled        = each.value.require_secure_transfer
  infrastructure_encryption_enabled = each.value.infrastructure_encryption

  # 🔹 Blob settings, including Soft Delete & Versioning
  blob_properties {
    versioning_enabled  = each.value.enable_versioning
    change_feed_enabled = each.value.enable_change_feed

    delete_retention_policy {
      days = each.value.blob_soft_delete_retention
    }
    container_delete_retention_policy {
      days = each.value.container_soft_delete_retention
    }
  }

  # 🔹 Networking
  network_rules {
    default_action = each.value.network_rules.default_action
    bypass         = each.value.network_rules.bypass
  }

  tags = each.value.tags
}


# Configure the AKS cluster
resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_cluster_name
  location            = azurerm_resource_group.aks.location
  resource_group_name = azurerm_resource_group.aks.name
  tags                = var.tags
  dns_prefix          = "${var.aks_cluster_name}-dns"
  #dns_prefix_private_cluster = var.dns_prefix

  node_resource_group = "${azurerm_resource_group.aks.name}-Infra"

  image_cleaner_interval_hours        = 48
  azure_policy_enabled                = true
  local_account_disabled              = true
  private_cluster_enabled             = true
  private_cluster_public_fqdn_enabled = true
  sku_tier                            = "Standard"
  node_os_upgrade_channel             = "None"

  azure_active_directory_role_based_access_control {
    admin_group_object_ids = ["aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa", "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb", "cccccccc-cccc-cccc-cccc-cccccccccccc", "dddddddd-dddd-dddd-dddd-dddddddddddd", "eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee", "ffffffff-ffff-ffff-ffff-ffffffffffff"]
    #managed                = true
    tenant_id = "00000000-0000-0000-0000-000000000000"
  }

  default_node_pool {
    name                         = "defagentpool"
    auto_scaling_enabled         = true
    max_count                    = 1
    min_count                    = 1
    zones                        = ["1", "2", "3"]
    vm_size                      = "Standard_D4s_v3"
    os_disk_size_gb              = 30
    os_disk_type                 = "Ephemeral"
    vnet_subnet_id               = azurerm_subnet.subnet_nodes.id
    node_labels                  = {} # Use an empty map if not required
    only_critical_addons_enabled = true
  }
  # prevents creation of default system node pool
  lifecycle {
    ignore_changes = [
      default_node_pool,
      upgrade_override
    ]
  }

  identity {
    type = "SystemAssigned"
  }

  key_vault_secrets_provider {
    secret_rotation_enabled = true
  }

  network_profile {
    network_plugin = "kubenet"
    network_policy = "calico"
    dns_service_ip = "10.11.0.10"
    service_cidr   = "10.11.0.0/16"
  }

  depends_on = [
    azurerm_virtual_hub_connection.vhubc
  ]

  timeouts {
    create = "20m"
    update = "20m"
    delete = "20m"
  }
}

# Define the default node pool for the AKS cluster
resource "azurerm_kubernetes_cluster_node_pool" "default_node_pool" {
  name                  = "defagentpool"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.aks.id
  vm_size               = "Standard_D4s_v3"
  count                 = 0
  depends_on = [
    azurerm_kubernetes_cluster.aks
  ]
}

# Define additional node pools for the AKS cluster
resource "azurerm_kubernetes_cluster_node_pool" "nodepools" {
  for_each              = { for nodepool in var.nodepools : nodepool.name => nodepool }
  tags                  = var.tags
  auto_scaling_enabled  = each.value.auto_scaling_enabled
  kubernetes_cluster_id = azurerm_kubernetes_cluster.aks.id
  min_count             = each.value.min_count
  max_count             = each.value.max_count
  mode                  = each.value.mode
  name                  = each.value.name
  node_taints           = each.value.node_taints
  os_disk_type          = each.value.os_disk_type
  os_disk_size_gb       = each.value.os_disk_size_gb
  vm_size               = each.value.vm_size
  vnet_subnet_id        = azurerm_subnet.subnet_nodes.id
  zones                 = each.value.zones
  upgrade_settings {
    max_surge = "10%"
  }
  lifecycle {
    # reevaluate this setting with benj&patrick
    ignore_changes = [
      max_count,
    ]
  }
  depends_on = [
    azurerm_kubernetes_cluster_node_pool.default_node_pool
  ]
}

# Create metric alerts for AKS cluster monitoring
resource "azurerm_monitor_metric_alert" "aks_alerts" {
  for_each = local.alert_rules

  name                = each.key
  resource_group_name = azurerm_resource_group.aks.name
  scopes              = each.value.scopes
  description         = each.value.description
  severity            = each.value.severity
  enabled             = true
  frequency           = each.value.frequency
  window_size         = each.value.window_size
  auto_mitigate       = true

  criteria {
    aggregation      = each.value.aggregation
    metric_name      = each.value.metric_name
    metric_namespace = each.value.metric_namespace
    operator         = each.value.operator
    threshold        = each.value.threshold

    dynamic "dimension" {
      for_each = lookup(each.value, "dimension", [])
      content {
        name     = dimension.value.name
        operator = dimension.value.operator
        values   = dimension.value.values
      }
    }
  }

  dynamic "action" {
    for_each = var.alert_action_group_ids
    content {
      action_group_id    = action.value
      webhook_properties = {}
    }
  }

  tags = var.tags
}

