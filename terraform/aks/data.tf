# data.tf
data "azurerm_virtual_hub" "vwan-hub-dew-001" {
  provider            = azurerm.dew
  name                = "Vwan-Hub-DEW-001"
  resource_group_name = "RG-VWANHub-DEW-001"
}
data "azurerm_virtual_hub" "vwan-hub-eastus-001" {
  provider            = azurerm.dew
  name                = "VWan-Hub-EASTUS-001"
  resource_group_name = "RG-VWANHub-DEW-001"
}