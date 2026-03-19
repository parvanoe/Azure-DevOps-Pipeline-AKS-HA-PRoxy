locals {
  vhub_ids = {
    "Vwan-Hub-DEW-001"    = data.azurerm_virtual_hub.vwan-hub-dew-001.id
    "VWan-Hub-EASTUS-001" = data.azurerm_virtual_hub.vwan-hub-eastus-001.id
  }

  alert_rules = {

    # —— Cluster Autoscaler ——————————————————————————————————————————————
    AKS_cluster_autoscaler_cluster_safe_to_autoscale = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "cluster_autoscaler_cluster_safe_to_autoscale"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Average"
      operator         = "LessThan"
      threshold        = 1
      severity         = 3
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert for sustained autoscaler issues (Cluster Health)"
    }

    # —— CPU Usage ——————————————————————————————————————————————————————————
    AKS_node_cpu_usage_percentage = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "node_cpu_usage_percentage"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Average"
      operator         = "GreaterThan"
      threshold        = 80
      severity         = 2
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert on sustained high node CPU usage"
    }

    # —— Node-Ready Status ————————————————————————————————————————————————————
    AKS_knsc_node_ready = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "kube_node_status_condition"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 1
      severity         = 2
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert when ≥2 nodes are not Ready"
      dimension = [
        { name = "condition", operator = "Include", values = ["Ready"] },
        { name = "status", operator = "Include", values = ["False"] }
      ]
    }

    # —— Critical Node-Conditions (keep strict) —————————————————————————————————————
    AKS_knsc_ContainerRuntimeProblem = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "kube_node_status_condition"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 1
      severity         = 2
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert when ≥2 nodes have a ContainerRuntimeProblem"
      dimension = [
        { name = "condition", operator = "Include", values = ["ContainerRuntimeProblem"] },
        { name = "status", operator = "Include", values = ["True"] }
      ]
    }

    AKS_knsc_FileSystemCorruptionProblem = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "kube_node_status_condition"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 1
      severity         = 2
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert when ≥2 nodes have a FileSystemCorruptionProblem"
      dimension = [
        { name = "condition", operator = "Include", values = ["FileSystemCorruptionProblem"] },
        { name = "status", operator = "Include", values = ["True"] }
      ]
    }

    AKS_knsc_KubeletProblem = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "kube_node_status_condition"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 1
      severity         = 2
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert when ≥2 nodes have a KubeletProblem"
      dimension = [
        { name = "condition", operator = "Include", values = ["KubeletProblem"] },
        { name = "status", operator = "Include", values = ["True"] }
      ]
    }

    AKS_knsc_ReadOnlyFileSystem = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "kube_node_status_condition"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 1
      severity         = 2
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert when ≥2 nodes have a ReadOnlyFileSystem"
      dimension = [
        { name = "condition", operator = "Include", values = ["ReadOnlyFileSystem"] },
        { name = "status", operator = "Include", values = ["True"] }
      ]
    }

    AKS_knsc_KernelDeadlock = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "kube_node_status_condition"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 1
      severity         = 1
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert when ≥2 nodes hit a KernelDeadlock"
      dimension = [
        { name = "condition", operator = "Include", values = ["KernelDeadlock"] },
        { name = "status", operator = "Include", values = ["True"] }
      ]
    }

    AKS_knsc_NetworkUnavailable = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "kube_node_status_condition"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 1
      severity         = 2
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert when ≥2 nodes have NetworkUnavailable"
      dimension = [
        { name = "condition", operator = "Include", values = ["NetworkUnavailable"] },
        { name = "status", operator = "Include", values = ["True"] }
      ]
    }

    # —— Pressure Conditions ——————————————————————————————————————————————————————
    AKS_knsc_MemoryPressure = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "kube_node_status_condition"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 1
      severity         = 2
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert when ≥2 nodes experience MemoryPressure"
      dimension = [
        { name = "condition", operator = "Include", values = ["MemoryPressure"] },
        { name = "status", operator = "Include", values = ["True"] }
      ]
    }

    AKS_knsc_DiskPressure = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "kube_node_status_condition"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 1
      severity         = 2
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert when ≥2 nodes experience DiskPressure"
      dimension = [
        { name = "condition", operator = "Include", values = ["DiskPressure"] },
        { name = "status", operator = "Include", values = ["True"] }
      ]
    }

    AKS_knsc_PIDPressure = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "kube_node_status_condition"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 1
      severity         = 3
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert when ≥2 nodes experience PIDPressure"
      dimension = [
        { name = "condition", operator = "Include", values = ["PIDPressure"] },
        { name = "status", operator = "Include", values = ["True"] }
      ]
    }

    # —— Frequent-Restart Alerts ————————————————————————————————————————————————
    AKS_knsc_FrequentContainerRestart = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "kube_node_status_condition"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 3
      severity         = 3
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert when >3 container restarts across nodes in 15m"
      dimension = [
        { name = "condition", operator = "Include", values = ["FrequentContainerRestart"] },
        { name = "status", operator = "Include", values = ["True"] }
      ]
    }

    AKS_knsc_FrequentDockerRestart = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "kube_node_status_condition"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 3
      severity         = 3
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert when >3 Docker restarts across nodes in 15m"
      dimension = [
        { name = "condition", operator = "Include", values = ["FrequentDockerRestart"] },
        { name = "status", operator = "Include", values = ["True"] }
      ]
    }

    AKS_knsc_FrequentKubeletRestart = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "kube_node_status_condition"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 3
      severity         = 3
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert when >3 Kubelet restarts across nodes in 15m"
      dimension = [
        { name = "condition", operator = "Include", values = ["FrequentKubeletRestart"] },
        { name = "status", operator = "Include", values = ["True"] }
      ]
    }

    AKS_knsc_FrequentUnregisterNetDevice = {
      scopes           = [azurerm_kubernetes_cluster.aks.id]
      metric_name      = "kube_node_status_condition"
      metric_namespace = "Microsoft.ContainerService/managedClusters"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 3
      severity         = 3
      frequency        = "PT5M"
      window_size      = "PT15M"
      description      = "Alert when >3 network-device unregisters across nodes in 15m"
      dimension = [
        { name = "condition", operator = "Include", values = ["FrequentUnregisterNetDevice"] },
        { name = "status", operator = "Include", values = ["True"] }
      ]
    }

    # —— Backup Health ————————————————————————————————————————————————————————
    BUP_BackupHealthEvent = {
      scopes           = [azurerm_data_protection_backup_vault.aks-bup.id]
      metric_name      = "BackupHealthEvent"
      metric_namespace = "Microsoft.DataProtection/BackupVaults"
      aggregation      = "Count"
      operator         = "GreaterThan"
      threshold        = 0
      severity         = 2
      frequency        = "PT1H"
      window_size      = "PT1H"
      description      = "Alert for critical backup vault failures"
      dimension = [
        { name = "healthStatus", operator = "Include", values = ["Failed", "Critical"] }
      ]
    }
  }
}
