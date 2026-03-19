# main.tf
# Public IPs for Load Balancer
resource "azurerm_public_ip" "pips" {
  count               = 5
  name                = "pip-${var.customertag}-${var.regiontag}-${var.servicetag}-${count.index + 1}"
  location            = data.azurerm_resource_group.rg.location
  resource_group_name = data.azurerm_resource_group.rg.name
  allocation_method   = "Static"
  tags                = var.tags
}

resource "azurerm_storage_account" "bootdiag_001" {
  name                     = var.bootdiag
  location                 = data.azurerm_resource_group.rg.location
  resource_group_name      = data.azurerm_resource_group.rg.name
  account_tier             = "Standard"
  account_replication_type = "LRS"
  tags                     = var.tags
}

# Load Balancer
resource "azurerm_lb" "loadbalancer" {
  name                = "LB-${var.customertag}-${var.regiontag}-${var.servicetag}-001"
  location            = data.azurerm_resource_group.rg.location
  resource_group_name = data.azurerm_resource_group.rg.name
  tags                = var.tags
  frontend_ip_configuration {
    name                 = "LoadBalancerFrontEnd1"
    public_ip_address_id = azurerm_public_ip.pips[0].id
  }
  frontend_ip_configuration {
    name                 = "LoadBalancerFrontEnd2"
    public_ip_address_id = azurerm_public_ip.pips[1].id
  }
  frontend_ip_configuration {
    name                 = "LoadBalancerFrontEnd3"
    public_ip_address_id = azurerm_public_ip.pips[2].id
  }
  frontend_ip_configuration {
    name                 = "LoadBalancerFrontEnd4"
    public_ip_address_id = azurerm_public_ip.pips[3].id
  }
  frontend_ip_configuration {
    name                 = "LoadBalancerFrontEnd5"
    public_ip_address_id = azurerm_public_ip.pips[4].id
  }
}

# Backend Address Pools
resource "azurerm_lb_backend_address_pool" "backend_pools" {
  count           = 2
  name            = "BackendPool-${count.index + 1}"
  loadbalancer_id = azurerm_lb.loadbalancer.id
}

# Load Balancer Probes for each backend port
resource "azurerm_lb_probe" "probes" {
  # The 'rules' local already has all unique backend ports, but we need to ensure we only create one probe per port.
  for_each = { for rule in local.rules : rule.backend_port => rule }

  name            = "tcp-probe-${each.key}"
  loadbalancer_id = azurerm_lb.loadbalancer.id
  protocol        = "Tcp"
  port            = each.value.backend_port
}

# SINGLE Load Balancer Rule for ALL pools
resource "azurerm_lb_rule" "lb_rules" {
  # Loop over the comprehensive 'rules' list we created in local.tf
  for_each = { for rule in local.rules : rule.key => rule }

  name                  = "haproxy-lb-rule-${each.value.frontend_port}-pool${each.value.pool_index + 1}-${each.value.pool_index == 0 ? each.value.frontend_ip_index + 1 : (each.value.frontend_ip_index - 2) + 1}"
  loadbalancer_id       = azurerm_lb.loadbalancer.id
  protocol              = "Tcp"
  frontend_port         = each.value.frontend_port
  backend_port          = each.value.backend_port
  disable_outbound_snat = true

  # Dynamically get the name of the frontend IP config based on the calculated index
  frontend_ip_configuration_name = azurerm_lb.loadbalancer.frontend_ip_configuration[each.value.frontend_ip_index].name

  # Reference the correct probe
  probe_id = azurerm_lb_probe.probes[each.value.backend_port].id

  # Dynamically assign to the correct backend pool based on the calculated index
  backend_address_pool_ids = [azurerm_lb_backend_address_pool.backend_pools[each.value.pool_index].id]

  idle_timeout_in_minutes = 5
}

# DYNAMIC Outbound Rule for Load Balancer
resource "azurerm_lb_outbound_rule" "outbound_rule" {
  # Loop over the unique frontend configurations we identified in the locals block
  for_each = { for config in local.active_frontend_configs : config.frontend_ip_index => config }

  name            = "OutboundRule-${each.key + 1}"
  loadbalancer_id = azurerm_lb.loadbalancer.id
  protocol        = "All" # "All" is generally recommended for outbound rules unless you need to restrict it

  # Use the pool_index from our dynamic config to associate with the correct backend pool
  backend_address_pool_id = azurerm_lb_backend_address_pool.backend_pools[each.value.pool_index].id

  allocated_outbound_ports = 10000 # This can be adjusted or turned into a variable if needed

  frontend_ip_configuration {
    # Reference the frontend IP configuration by its dynamic index
    name = azurerm_lb.loadbalancer.frontend_ip_configuration[each.key].name
  }
}

# SSH Key
resource "tls_private_key" "ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Generate Admin Password
resource "random_password" "admin_password" {
  length  = 16
  special = true
}

# Network Interfaces
resource "azurerm_network_interface" "nics" {
  for_each            = { for vm in var.vm_info : vm.name => vm }
  name                = "${each.value.name}-nic"
  location            = data.azurerm_resource_group.rg.location
  resource_group_name = data.azurerm_resource_group.rg.name
  tags                = var.tags
  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.azurerm_subnet.subnet.id
    private_ip_address_allocation = "Static"
    private_ip_address            = each.value.ip
  }
}

# Virtual Machines
resource "azurerm_linux_virtual_machine" "vms" {
  for_each                        = { for vm in var.vm_info : vm.name => vm }
  name                            = each.value.name
  location                        = data.azurerm_resource_group.rg.location
  resource_group_name             = data.azurerm_resource_group.rg.name
  size                            = "Standard_D4s_v3"
  admin_username                  = "coreadmin"
  admin_password                  = random_password.admin_password.result
  disable_password_authentication = false
  patch_assessment_mode           = "AutomaticByPlatform"
  tags                            = var.tags

  admin_ssh_key {
    username   = "coreadmin"
    public_key = tls_private_key.ssh_key.public_key_openssh
  }

  network_interface_ids = [azurerm_network_interface.nics[each.value.name].id]
  zone                  = each.value.zone

  source_image_reference {
    publisher = "RedHat"
    offer     = "RHEL"
    sku       = "90-gen2"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = 64
  }

  boot_diagnostics {
    storage_account_uri = azurerm_storage_account.bootdiag_001.primary_blob_endpoint
  }
  lifecycle {
    ignore_changes = []
  }
}

# Associates each network interface with the appropriate Azure Load Balancer backend address pool.
# The association is determined by mapping VM names to backend pools using a for_each map.
# - network_interface_id: References the NIC resource for each VM.
# - ip_configuration_name: Specifies the NIC IP configuration to associate.
# - backend_address_pool_id: Selects the correct backend pool based on the mapping ("BackendPool-1" or "BackendPool-2").
resource "azurerm_network_interface_backend_address_pool_association" "nic_to_backend" {
  for_each = {
    "${var.vm_info[0].name}" = "BackendPool-1"
    "${var.vm_info[1].name}" = "BackendPool-1"
    "${var.vm_info[2].name}" = "BackendPool-2"
    "${var.vm_info[3].name}" = "BackendPool-2"
  }
  network_interface_id    = azurerm_network_interface.nics[each.key].id
  ip_configuration_name   = "internal"
  backend_address_pool_id = element(azurerm_lb_backend_address_pool.backend_pools.*.id, each.value == "BackendPool-1" ? 0 : 1)
}
