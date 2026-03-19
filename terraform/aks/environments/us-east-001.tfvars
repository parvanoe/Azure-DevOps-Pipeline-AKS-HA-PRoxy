# us-east-001.tfvars
# Identity & Basic Setup
tenant_id           = "00000000-0000-0000-0000-000000000000" # Example Tenant
subscription_id     = "22222222-2222-2222-2222-222222222222" # MAIN SUB: US-East-001
subscription_id_dew = "11111111-1111-1111-1111-111111111111" # HUB Sub: Germany-West-Central-001
location            = "eastus"
rg_name             = "RG-AKS-USEast-001" # "RG-${var.aks_cluster_name}"
tags = {
  Environment = "Prod"
  project     = "USEast"
  Region      = "US East"
  CostCenter = "100000000"
  Deployed_by = "Terraform"
}

# Networking
vnet                  = "VNET-AKS-USEast-001" # "VNET-${var.aks_cluster_name}"
vnet_address_space    = ["10.21.2.0/23"]
sn_nodes              = "SN-AKS-USEast-001" # "SN-${var.aks_cluster_name}""
subnet_address_nodes  = ["10.21.2.0/24"]
sn_backup             = "SN-AKS-USEast-Backup" # "SN-${var.aks_cluster_name}-Backup"
subnet_address_backup = ["10.21.3.0/28"]
vwan_hub              = "VWan-Hub-EASTUS-001"
vnet_connection_name  = "VNET-AKS-USEast-001" # "VNET-${var.aks_cluster_name}"
private_endpoints = [
  {
    name                    = "PE-Storage-AKS-USEast-001"     # "PE-Storage-${var.aks_cluster_name}"
    nic_name                = "PE-Storage-AKS-USEast-001-nic" # "PE-Storage-${var.aks_cluster_name}-nic"
    service_connection_name = "PE-Storage-AKS-USEast-001"     # "PE-Storage-${var.aks_cluster_name}"
    subresources            = ["blob"]
  }
]

# AKS
aks_cluster_name = "AKS-USEast-001"
storage_acc_name = "storeaksuseast001"
backup_vault     = "BU-AKS-USEAST-001" # "BU-${var.aks_cluster_name}"
nodepools = [
  {
    name                 = "agentpool"
    mode                 = "System"
    auto_scaling_enabled = true
    max_count            = 3
    min_count            = 2
    zones                = ["1", "2", "3"]
    vm_size              = "Standard_D4s_v3"
    os_disk_size_gb      = 30
    os_disk_type         = "Ephemeral"
    node_taints          = ["CriticalAddonsOnly=true:NoSchedule"]
    node_labels          = {} # Use an empty map if not required
  },
  {
    name                 = "userpool"
    mode                 = "User"
    auto_scaling_enabled = true
    max_count            = 3
    min_count            = 3
    zones                = ["1", "2", "3"]
    vm_size              = "Standard_E8ads_v5"
    os_disk_size_gb      = 128
    os_disk_type         = "Ephemeral"
    node_taints          = [] # Use an empty list if not required
    node_labels          = {} # Use an empty map if not required
  }
]

# Storage
public_network_access_enabled = true
storage_accounts = [
  {
    name                            = "storepublicuseast001"
    account_kind                    = "StorageV2"
    account_tier                    = "Standard"
    account_replication_type        = "ZRS"
    enable_hns                      = true
    access_tier                     = "Hot"
    allow_blob_public_access        = false
    blob_soft_delete_retention      = 7
    container_soft_delete_retention = 7
    enable_versioning               = false
    enable_change_feed              = false
    enable_nfs_v3                   = false
    enable_sftp                     = true
    enable_large_file_share         = true
    soft_delete_retention_file      = 7
    require_secure_transfer         = true
    storage_account_key_access      = true
    min_tls_version                 = "TLS1_2"
    infrastructure_encryption       = false
    network_rules = {
      default_action = "Allow"
      bypass         = ["AzureServices"]
    }
    tags = {
      Environment = "Prod"
      project     = "USEast"
      Region      = "US East"
      CostCenter = "100000000"
    }
  }
]

# Monitoring
frequency   = "PT5M"
window_size = "PT5M"
alert_action_group_ids = [
  "/subscriptions/44444444-4444-4444-4444-444444444444/resourcegroups/global-monitoring-001/providers/microsoft.insights/actiongroups/ag-splunk",
  "/subscriptions/44444444-4444-4444-4444-444444444444/resourcegroups/global-monitoring-001/providers/microsoft.insights/actiongroups/example_sn_trigger",
]
