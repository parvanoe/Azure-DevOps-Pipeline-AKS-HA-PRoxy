# variables.tf
variable "tenant_id" {
  description = "Tenant ID"
  type        = string
}

variable "subscription_id" {
  description = "Subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
}

variable "location" {
  description = "The location where the resources will be created"
  type        = string
}

variable "environment" {
  description = "Dev/Prod/..."
  type        = string
}

variable "vwan_name" {
  description = "Name of the vwan"
  type        = string
}

variable "tags" {
  description = "A map of tags to assign to the resources"
  type        = map(string)
  default     = {}
}

# Variable for VM Info
variable "vhubs" {
  type = list(object({
    vhub_name        = string
    vhub_tag_region  = string
    vhub_add_prefix  = string
    vhub_location    = string
    vhub_tag_project = string
    vhub_sku         = string
  }))
}
