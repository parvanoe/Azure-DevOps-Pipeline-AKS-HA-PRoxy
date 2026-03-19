# outputs.tf
# Save Terraform outputs to a JSON file
resource "local_file" "terraform_outputs_json" {
  content = jsonencode({
    resource_group_name = azurerm_resource_group.vwanhub.name
    vwan_id             = azurerm_virtual_wan.vwangwc.id
    vhub_ids            = { for k, v in azurerm_virtual_hub.vhubs : k => v.id }
    vhub_names          = { for k, v in azurerm_virtual_hub.vhubs : k => v.name }
    vhub_locations      = { for k, v in azurerm_virtual_hub.vhubs : k => v.location }
    vhub_locations      = { for k, v in azurerm_virtual_hub.vhubs : k => v.address_prefix }
  })
  filename = "${path.module}/vwan.json"
}
