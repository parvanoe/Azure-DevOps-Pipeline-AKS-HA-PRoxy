# eu-west-01.tfvars
# Identity & Basic Setup
tenant_id           = "00000000-0000-0000-0000-000000000000" # Example Tenant
subscription_id     = "11111111-1111-1111-1111-111111111111" # MAIN SUB: Germany-West-Central-001
subscription_id_dew = "11111111-1111-1111-1111-111111111111" # HUB Sub: Germany-West-Central-001
location            = "germanywestcentral"
rg_name             = "RG-AKS-GEW-001" # "RG-${var.aks_cluster_name}"
tags = {
  Environment = "Prod"
  Project     = "Germany-West-01-AKS"
  Region      = "Germany West Central"
  CostCenter = "100000000"
  Deployed_by = "Terraform"
}

# Network
vnet                  = "VNET-AKS-DEW-001" # "VNET-${var.aks_cluster_name}"
vnet_address_space    = ["10.20.2.0/23"]
sn_nodes              = "SN-AKS-DEW-001" # "SN-${var.aks_cluster_name}""
subnet_address_nodes  = ["10.20.2.0/24"]
sn_backup             = "SN-AKS-Backup" # "SN-${var.aks_cluster_name}-Backup"
subnet_address_backup = ["10.20.3.0/28"]
vwan_hub              = "Vwan-Hub-DEW-001"
vnet_connection_name  = "AKSdew01-2-vwanhibdew" # "VNET-${var.aks_cluster_name}"
private_endpoints = [
  {
    name                    = "Pepaks01store"                                          # "PE-Storage-${var.aks_cluster_name}"
    nic_name                = "Pepaks01store.nic.00000000-0000-0000-0000-000000000000" # "PE-Storage-${var.aks_cluster_name}-nic"
    service_connection_name = "Pepaks01store_00000000-0000-0000-0000-000000000000"     # "PE-Storage-${var.aks_cluster_name}"
    subresources            = ["blob"]
  },
  {
    name                    = "Pepaks01queue"     # "PE-Queue-${var.aks_cluster_name}"
    nic_name                = "Pepaks01queue-nic" # "PE-Queue-${var.aks_cluster_name}-nic"
    service_connection_name = "Pepaks01queue"     # "PE-Storage-${var.aks_cluster_name}"
    subresources            = ["queue"]
  }
]

# AKS
aks_cluster_name = "AKS-DEW-01"
storage_acc_name = "storeaksdew01"
backup_vault     = "BU-AKS-DEW-01" # "BU-${var.aks_cluster_name}"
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
    max_count            = 12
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
storage_accounts              = []

# Monitoring
frequency   = "PT5M"
window_size = "PT5M"
alert_action_group_ids = [
  "/subscriptions/44444444-4444-4444-4444-444444444444/resourcegroups/global-monitoring-001/providers/microsoft.insights/actiongroups/ag-splunk",
  "/subscriptions/44444444-4444-4444-4444-444444444444/resourcegroups/global-monitoring-001/providers/microsoft.insights/actiongroups/example_sn_trigger",
]
