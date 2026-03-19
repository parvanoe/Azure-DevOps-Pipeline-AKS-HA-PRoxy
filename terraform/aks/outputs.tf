# outputs.tf
resource "local_file" "kubeconfig" {
  content  = azurerm_kubernetes_cluster.aks.kube_config_raw
  filename = "${path.module}/${var.aks_cluster_name}_kubeconfig"
}

# Save Terraform outputs to a JSON file
resource "local_file" "terraform_outputs_json" {
  content = jsonencode({
    resource_group_name = azurerm_resource_group.aks.name
    aks_cluster_name    = azurerm_kubernetes_cluster.aks.name

  })
  filename = "${path.module}/${var.aks_cluster_name}.json"
}