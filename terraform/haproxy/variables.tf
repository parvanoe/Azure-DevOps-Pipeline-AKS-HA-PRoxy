# variables.tf

variable "subscription_id" {
  type = string
}

variable "tenant_id" {
  type = string
}

variable "regiontag" {
  type = string
}

variable "customertag" {
  type = string
}

variable "servicetag" {
  type = string
}

variable "tags" {
  description = "A map of tags to assign to the resources"
  type        = map(string)
  default     = {}
}

variable "bootdiag" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "vnet_name" {
  type = string
}

variable "subnet_name" {
  type = string
}

variable "location" {
  type = string
}

# Variable for VM Info
variable "vm_info" {
  type = list(object({
    name    = string
    ip      = string
    mgnt_ip = string
    zone    = number
  }))
}
# NEW STUFF
# Variables for Load Balancer Rules and Probes
variable "frontend_ports_to_backend_ports" {
  type = map(list(number))
}
