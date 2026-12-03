variable "prefix" {
  description = "Prefix for all GCP resources created by this module."
  type        = string
}

variable "region" {
  description = "GCP region to deploy to."
  type        = string
}

variable "project_id" {
  description = "Project ID for dbx-proxy resources."
  type        = string
}

variable "tags" {
  description = "Additional tags (GCP labels) to apply to all resources created by this module."
  type        = map(string)
}

variable "vpc_id" {
  description = "VPC self link for the internal load balancer."
  type        = string
}

variable "subnet_id" {
  description = "Subnet self link for the internal load balancer."
  type        = string
}

variable "psc_subnet_id" {
  description = "Private Service Connect subnet self link for the service attachment."
  type        = string
}

variable "mig_instance_group" {
  description = "Instance group of the dbx-proxy managed instance group, used as load balancer backend."
  type        = string
}

variable "dbx_proxy_health_port" {
  description = "Port on which the dbx-proxy instances expose a TCP health check."
  type        = number
}

variable "dbx_proxy_listener" {
  description = "Listener configuration."
  type = list(object({
    name = string
    mode = string # "tcp" or "http"
    port = number
    routes = list(object({
      name    = string
      domains = list(string)
      destinations = list(object({
        name = string
        host = string
        port = number
      }))
    }))
  }))
}
