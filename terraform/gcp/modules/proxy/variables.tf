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

variable "networking_project_id" {
  description = "Project ID where the VPC and subnets reside, used for firewall rules."
  type        = string
}

variable "tags" {
  description = "Additional tags (GCP labels) to apply to all resources created by this module."
  type        = map(string)
}

variable "service_account_id" {
  description = "Account ID of the service account for dbx-proxy instances."
  type        = string
}

variable "vpc_id" {
  description = "VPC self link used for firewall rules."
  type        = string
}

variable "subnet_id" {
  description = "Subnet self link for the managed instance group."
  type        = string
}

variable "subnet_cidr" {
  description = "Subnet CIDR block used for firewall ingress."
  type        = string
}

variable "psc_subnet_cidr" {
  description = "Private Service Connect subnet CIDR block used for firewall ingress."
  type        = string
}

variable "ilb_health_check_id" {
  description = "Health check ID used for auto-healing of the managed instance group."
  type        = string
}

variable "instance_type" {
  description = "GCE machine type for dbx-proxy instances."
  type        = string
}

variable "image" {
  description = "Boot image for dbx-proxy instances. When null, the latest Ubuntu 24.04 LTS image matching instance_type's architecture is used."
  type        = string
}

variable "max_capacity" {
  description = "Maximum number of dbx-proxy instances."
  type        = number
}

variable "dbx_proxy_image_version" {
  description = "Docker image version for dbx-proxy."
  type        = string
}

variable "dbx_proxy_health_port" {
  description = "Port on which the dbx-proxy instances expose a TCP health check."
  type        = number
}

variable "dbx_proxy_max_connections" {
  description = "Override dbx-proxy maxconn (default derived from instance_type)."
  type        = number
}

variable "dbx_proxy_listener" {
  description = "Listener configuration used to build firewall rules."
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
