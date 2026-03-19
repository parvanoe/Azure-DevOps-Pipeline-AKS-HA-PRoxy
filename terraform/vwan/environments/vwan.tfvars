# vwan.tfvars
# Identity & Basic Setup
tenant_id           = "00000000-0000-0000-0000-000000000000" # Example Tenant
subscription_id     = "11111111-1111-1111-1111-111111111111" # Germany-West-Central-001
resource_group_name = "RG-VWANHub-DEW-001"                   # contains all vhubs
location            = "germanywestcentral"
environment         = "Prod"
tags = {
  Environment = "Prod"
  CostCenter = "100000000"
  Project     = "de-west-OCI"
  Region      = "Germany West Central"
  Deployed_by = "Terraform"
}
# Network
vwan_name = "VWAN-dew-01"
vhubs = [
  {
    vhub_name        = "Vwan-Hub-DEW-001"
    vhub_tag_region  = "Germany West Central"
    vhub_tag_project = "platform germany west"
    vhub_add_prefix  = "10.20.0.0/23"
    vhub_location    = "germanywestcentral"
    vhub_sku         = "Standard"
  },
  {
    vhub_name        = "VWan-Hub-EASTUS-001"
    vhub_tag_region  = "USEast"
    vhub_tag_project = "platformUSeast"
    vhub_add_prefix  = "10.21.0.0/23"
    vhub_location    = "eastus"
    vhub_sku         = "Standard"
  }
]
