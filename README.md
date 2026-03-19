# AKS Infrastructure — Terraform & Ansible

Azure infrastructure-as-code repository for deploying and managing AKS clusters and their dependencies. Covers three layers of infrastructure managed via separate Terraform modules and Azure DevOps pipelines.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────┐
│                    Azure VWAN                        │
│   ┌──────────────────┐   ┌──────────────────────┐   │
│   │  VWAN Hub EU West│   │  VWAN Hub US East    │   │
│   └────────┬─────────┘   └──────────┬───────────┘   │
└────────────┼──────────────────────── ┼───────────────┘
             │                         │
   ┌─────────▼──────────┐   ┌─────────▼──────────┐
   │   AKS Clusters     │   │   AKS Clusters      │
   │   (EU West)        │   │   (US East)         │
   └─────────┬──────────┘   └─────────┬───────────┘
             │                         │
   ┌─────────▼──────────────────────── ▼───────────┐
   │           HAProxy VMs (per region)             │
   │   Load Balancer → VM Pool → AKS Ingress        │
   └────────────────────────────────────────────────┘
```

Traffic flows from the public internet through an Azure Load Balancer to a pool of HAProxy VMs, which forward requests to the appropriate AKS cluster ingress endpoints. All components are connected through Azure VWAN hubs.

---

## Repository Structure

```
.
├── pipelines/                          # Azure DevOps pipeline definitions
│   ├── vwan.yaml                       # VWAN deployment pipeline
│   ├── aks.yaml                        # AKS cluster deployment pipeline
│   ├── haproxy.yaml                    # HAProxy VM deployment pipeline
│   └── templates/                      # Reusable pipeline step templates
│       ├── general/
│       │   └── detect-destruction.yaml # Scans plan for destructive changes
│       ├── aks/
│       │   ├── download-blobs.yaml
│       │   ├── upload-plan.yaml
│       │   └── upload-output.yaml
│       ├── haproxy/
│       │   ├── download-blobs.yaml
│       │   ├── upload-plan.yaml
│       │   ├── upload-output.yaml
│       │   ├── redeploy-dev.yaml       # Rolling redeploy of dev VMs
│       │   └── redeploy-prod.yaml      # Rolling redeploy of prod VMs
│       └── vwan/
│           ├── download-blobs.yaml
│           ├── upload-plan.yaml
│           └── upload-output.yaml
│
├── terraform/                          # Terraform modules (one per service)
│   ├── aks/                            # AKS cluster module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   ├── provider.tf
│   │   ├── data.tf
│   │   ├── locals.tf
│   │   └── environments/               # One tfvars file per cluster
│   │       ├── eu-west-01.tfvars
│   │       ├── eu-west-prod-001.tfvars
│   │       ├── eu-west-sso-001.tfvars
│   │       ├── eu-west-analytics-01.tfvars
│   │       ├── eu-west-analytics-prod-001.tfvars
│   │       ├── us-east-001.tfvars
│   │       ├── us-east-prod-001.tfvars
│   │       ├── us-east-sso-001.tfvars
│   │       ├── us-east-analytics-001.tfvars
│   │       └── us-east-analytics-prod-001.tfvars
│   ├── haproxy/                        # HAProxy VM module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   ├── provider.tf
│   │   ├── data.tf
│   │   ├── locals.tf
│   │   └── environments/               # One tfvars file per region
│   │       ├── eu-west.tfvars
│   │       └── us-east.tfvars
│   └── vwan/                           # VWAN and hub module
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── provider.tf
│       ├── data.tf
│       ├── locals.tf
│       └── environments/
│           └── vwan.tfvars
│
└── ansible/                            # Ansible post-configuration
    └── haproxy/
        ├── main.yaml                   # Playbook: deploy HAProxy config
        ├── inventory/
        │   └── hosts                   # HAProxy VM inventory
        └── files/
            └── haproxy.cfg             # HAProxy configuration file
```

---

## Prerequisites

- **Azure DevOps** with the following service connections configured:
  - `MGNT_ServiceConnection_001` — access to the Terraform state storage account
  - `Customer_ServiceConnection_001` — access to the target subscription for resource deployment
- **Azure Storage Account** (`sttfstorageexample001`, container: `customers`) for storing Terraform state, plans, and outputs
- **Azure DevOps Environment** named `Production` with an approval check configured
- **Self-hosted agent** with the label `role = ansible-controller` for Ansible post-configuration (HAProxy pipeline only)
- **Terraform** `>= 1.12.1`

---

## Deployment Order

When deploying from scratch, the modules must be deployed in this order:

```
1. VWAN      →  pipelines/vwan.yaml
2. AKS       →  pipelines/aks.yaml
3. HAProxy   →  pipelines/haproxy.yaml
```

VWAN must exist before AKS clusters can connect to it. HAProxy is deployed last as it routes traffic to the AKS ingress endpoints.

---

## Pipelines

All pipelines are triggered manually from the Azure DevOps UI. They follow the same two-stage pattern:

### Plan → Apply workflow

```
[Plan stage]
  terraform init
  download existing artifacts from blob storage
  terraform plan -out=<name>.tfplan
  detect-destruction check
  upload plan to blob storage

[Apply/Destroy stage]  ← requires manual approval if destructive changes detected
  terraform init
  download plan from blob storage
  terraform apply / destroy
  upload outputs to blob storage
```

The `detect-destruction.yaml` template scans the plan JSON for `delete` or `replace` actions. If any are found, the apply stage requires manual approval via the Azure DevOps `Production` environment gate. Plans with only additions pass through without approval.

### pipelines/vwan.yaml

Manages the VWAN and virtual hub resources.

| Parameter | Options | Default |
|-----------|---------|---------|
| `service` | `vwan` | `vwan` |
| `terraformCommand` | `plan`, `apply` | `plan` |

### pipelines/aks.yaml

Manages individual AKS clusters. Each cluster has its own tfvars file in `terraform/aks/environments/` and a separate remote state.

| Parameter | Options | Default |
|-----------|---------|---------|
| `cluster` | See table below | `eu-west-01` |
| `terraformCommand` | `plan`, `apply` | `plan` |

**Available clusters:**

| tfvars file | Region | Type |
|-------------|--------|------|
| `eu-west-01.tfvars` | EU West | Dev |
| `eu-west-prod-001.tfvars` | EU West | Prod |
| `eu-west-sso-001.tfvars` | EU West | SSO |
| `eu-west-analytics-01.tfvars` | EU West | Analytics Dev |
| `eu-west-analytics-prod-001.tfvars` | EU West | Analytics Prod |
| `us-east-001.tfvars` | US East | Dev |
| `us-east-prod-001.tfvars` | US East | Prod |
| `us-east-sso-001.tfvars` | US East | SSO |
| `us-east-analytics-001.tfvars` | US East | Analytics Dev |
| `us-east-analytics-prod-001.tfvars` | US East | Analytics Prod |

**Resources created per cluster:** Resource Group, VNet, Subnets, AKS cluster, Node pools, Backup Vault, Private Endpoints, Storage Accounts, Metric Alerts.

### pipelines/haproxy.yaml

Manages HAProxy VM infrastructure per region. After Terraform provisioning, an Ansible job runs on the `ansible-controller` agent to deploy the HAProxy configuration.

| Parameter | Options | Default |
|-----------|---------|---------|
| `region` | `eu-west`, `us-east` | `eu-west` |
| `terraformCommand` | `plan`, `apply`, `redeploy_dev`, `redeploy_prod` | `plan` |

**Redeploy commands** perform a rolling `terraform apply -replace` on target VMs one at a time (60-second pause between each), without redeploying the full infrastructure:
- `redeploy_dev` — replaces dev VMs (`vm-eu-west-001/002`, `vm-us-east-001/002`)
- `redeploy_prod` — replaces prod VMs (`vm-eu-west-003/004`, `vm-us-east-003/004`)

**Resources created per region:** 4× RHEL Linux VMs across availability zones 1 & 2, Azure Load Balancer with 5 public IPs and 2 backend pools, Network Interfaces, Boot Diagnostics Storage Account, SSH key pair, Admin password.

---

## Artifact Storage

All Terraform artifacts are stored in Azure Blob Storage and shared between pipeline stages:

| Artifact | Blob path |
|----------|-----------|
| AKS state | `customer/aks/tf_state/<cluster>.tfstate` |
| AKS plan | `customer/aks/tf_plan/<cluster>.tfplan` |
| AKS output | `customer/aks/tf_output/<cluster>.json` |
| AKS kubeconfig | `customer/aks/tf_output/<cluster>_kubeconfig` |
| HAProxy state | `customer/haproxy/tf_state/<region>.tfstate` |
| HAProxy plan | `customer/haproxy/tf_plan/<region>.tfplan` |
| HAProxy output | `customer/haproxy/tf_output/<region>.json` |
| HAProxy SSH key | `customer/haproxy/tf_output/id_rsa_<region>` |
| VWAN state | `customer/vwan/tf_state/vwan.tfstate` |
| VWAN plan | `customer/vwan/tf_plan/vwan.tfplan` |
| VWAN output | `customer/vwan/tf_outputs/vwan.json` |

---

## Adding a New AKS Cluster

1. Create a new file in `terraform/aks/environments/` following the naming pattern `<region>-<purpose>-<index>.tfvars`. Use an existing file as a template.
2. Fill in all required variables (see `terraform/aks/variables.tf` for the full list).
3. Add the new cluster name to the `values` list under the `cluster` parameter in `pipelines/aks.yaml`.
4. Run the pipeline with `terraformCommand: plan` to validate, then `apply`.

## Adding a New HAProxy Region

1. Create a new file in `terraform/haproxy/environments/` following the naming pattern `<region>.tfvars`.
2. Add the region to the `values` list under the `region` parameter in `pipelines/haproxy.yaml`.
3. Add the new VM IPs to `ansible/haproxy/inventory/hosts`.
4. Run the pipeline with `terraformCommand: plan` then `apply`.

---

## Ansible — HAProxy Configuration

After each HAProxy Terraform apply, the pipeline runs an Ansible playbook on the `ansible-controller` agent to push the HAProxy configuration:

- **Playbook:** `ansible/haproxy/main.yaml`
- **Inventory:** `ansible/haproxy/inventory/hosts`
- **Config source:** `ansible/haproxy/files/haproxy.cfg`

The playbook backs up the existing config, deploys the new one, validates it with `haproxy -c`, and reloads the service — with zero downtime.

---

## TODO

- Secret management via Key Vault (SSH keys and admin passwords currently stored in blob storage)
