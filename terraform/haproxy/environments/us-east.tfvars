# us-east.tfvars
# Example Target Tenant
tenant_id           = "00000000-0000-0000-0000-000000000000" # Example Tenant
subscription_id     = "33333333-3333-3333-3333-333333333333" # US-East-platform-001
resource_group_name = "RG-USEAST-HAPROXY-001"
location            = "East US"
vnet_name           = "VNET-Shared-USEast-HAProxy-002"
subnet_name         = "default"
bootdiag            = "habootdiag003"
regiontag           = "USEAST"
customertag         = "example"
servicetag          = "HAProxy"
tags = {
  Region = "US East"
  CostCenter = "100000000"
  Deployed_by = "Terraform"
}
vm_info = [
  { name = "vm-us-east-001", ip = "10.21.200.4", mgnt_ip = "172.22.192.10", zone = 1 },
  { name = "vm-us-east-002", ip = "10.21.200.5", mgnt_ip = "172.22.192.11", zone = 2 },
  { name = "vm-us-east-003", ip = "10.21.200.6", mgnt_ip = "172.22.192.14", zone = 1 },
  { name = "vm-us-east-004", ip = "10.21.200.7", mgnt_ip = "172.22.192.40", zone = 2 }
]

# Define the mapping between frontend ports and backend ports
frontend_ports_to_backend_ports = {
  443 = [44301, 44302, 44303, 44304, 44305],
  80  = [8001, 8002, 8003, 8004, 8005]
}
