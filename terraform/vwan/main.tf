# main.tf
# Define a resource group for the Virtual WAN Hub
resource "azurerm_resource_group" "vwanhub" {
  location = var.location
  name     = var.resource_group_name
  tags     = var.tags
  lifecycle {
    prevent_destroy = true
  }
}

# Create a Virtual WAN resource
resource "azurerm_virtual_wan" "vwangwc" {
  location            = azurerm_resource_group.vwanhub.location
  name                = var.vwan_name
  resource_group_name = azurerm_resource_group.vwanhub.name
  lifecycle {
    prevent_destroy = true
  }
  tags = var.tags
}

# Define multiple Virtual Hubs within the Virtual WAN
resource "azurerm_virtual_hub" "vhubs" {
  for_each            = { for vhub in var.vhubs : vhub.vhub_name => vhub }
  name                = each.value.vhub_name
  address_prefix      = each.value.vhub_add_prefix
  location            = each.value.vhub_location
  resource_group_name = var.resource_group_name
  sku                 = each.value.vhub_sku
  tags                = var.tags
  virtual_wan_id      = azurerm_virtual_wan.vwangwc.id
  lifecycle {
    prevent_destroy = true
  }
}
