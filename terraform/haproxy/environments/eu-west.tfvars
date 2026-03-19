# eu-west.tfvars
# Example Target Tenant
tenant_id           = "00000000-0000-0000-0000-000000000000" # Example Tenant
subscription_id     = "11111111-1111-1111-1111-111111111111" # Germany-West-Central-001
resource_group_name = "RG-DEW-HAPROXY-001"
location            = "Germany West Central "
vnet_name           = "VNET-Shared-DEW-HAProxy-002"
subnet_name         = "default"
bootdiag            = "habootdiag004"
regiontag           = "DEW"
customertag         = "example"
servicetag          = "HAProxy"
tags = {
  Region = "Germany West Central"
  CostCenter = "100000000"
  Deployed_by = "Terraform"
}
vm_info = [
  { name = "vm-eu-west-001", ip = "10.20.200.4", mgnt_ip = "172.22.192.4", zone = 1 },
  { name = "vm-eu-west-002", ip = "10.20.200.5", mgnt_ip = "172.22.192.5", zone = 2 },
  { name = "vm-eu-west-003", ip = "10.20.200.6", mgnt_ip = "172.22.192.6", zone = 1 },
  { name = "vm-eu-west-004", ip = "10.20.200.7", mgnt_ip = "172.22.192.9", zone = 2 }
]

# Define the mapping between frontend ports and backend ports
frontend_ports_to_backend_ports = {
  443 = [44301, 44302, 44303, 44304, 44305]
}
