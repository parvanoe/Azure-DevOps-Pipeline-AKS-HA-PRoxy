# outputs.tf
# Save rsa key to file
resource "local_file" "private_key" {
  content  = tls_private_key.ssh_key.private_key_pem
  filename = abspath("${path.module}/id_rsa_${lower(var.regiontag)}")
}

# Save Terraform outputs to a JSON file
resource "local_file" "terraform_outputs_json" {
  content = jsonencode({
    private_key_pem          = tls_private_key.ssh_key.private_key_pem
    admin_user               = "coreadmin"
    admin_pw                 = random_password.admin_password.result
    vm_ips                   = { for vm in azurerm_linux_virtual_machine.vms : vm.name => vm.private_ip_address }
    ssh_commands             = { for vm in var.vm_info : vm.name => "ssh -i $env:USERPROFILE\\.ssh\\id_rsa_${lower(var.regiontag)} coreadmin@${vm.mgnt_ip} -o StrictHostKeyChecking=no" }
    load_balancer_public_ips = { for ip in azurerm_public_ip.pips : ip.name => ip.ip_address }
  })
  filename = abspath("${path.module}/${lower(var.regiontag)}.json")
}
