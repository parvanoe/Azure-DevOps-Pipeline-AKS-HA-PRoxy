# local.tf

locals {
  # This local creates a definitive list of all rules to be created.
  # For each rule, it calculates which frontend IP to use and which backend pool to target.
  rules = flatten([
    # Loop through the map of {443=[...], 80=[...]} from your .tfvars
    for fe_port, be_ports in var.frontend_ports_to_backend_ports : [

      # For each backend port in the list (e.g., 44301, 44302, etc.)
      for i, be_port in be_ports : {

        # Create a unique key for the for_each loop
        key = "${fe_port}-${be_port}"

        frontend_port = fe_port
        backend_port  = be_port

        # Use the index 'i' to determine the frontend IP. 
        # This maps 44301->FE1, 44302->FE2, 8001->FE1, 8002->FE2 etc.
        # We use the modulo operator (%) to wrap around the number of frontend IPs per pool.
        frontend_ip_index = i

        # Assign to a backend pool based on the original logic.
        # The first 2 rules of each service go to BackendPool-1 (index 0).
        # The next 3 rules of each service go to BackendPool-2 (index 1).
        pool_index = i < 2 ? 0 : 1
      }
    ]
  ])
  # --- NEW SECTION ---
  # Create a distinct list of the frontend IP configurations that are in use.
  # This will be the basis for our dynamic outbound rules.
  active_frontend_configs = distinct([
    for rule in local.rules : {
      # We need the index to reference the frontend IP and the pool it's associated with.
      frontend_ip_index = rule.frontend_ip_index
      pool_index        = rule.pool_index
    }
  ])
}

