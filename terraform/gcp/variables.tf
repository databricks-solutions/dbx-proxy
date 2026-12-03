variable "prefix" {
  description = "Prefix for all GCP resources created by this module (lowercase letters, digits and hyphens, max. 20 characters)."
  type        = string
  default     = null
  validation {
    condition     = var.prefix == null || can(regex("^[a-z][-a-z0-9]{0,19}$", var.prefix))
    error_message = "prefix must start with a lowercase letter, contain only lowercase letters, digits and hyphens, and be at most 20 characters long."
  }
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
  description = "Project ID where the VPC and subnets reside, e.g. a Shared VPC host project. Defaults to project_id if not set."
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional tags to apply to all resources created by this module (applied as GCP labels)."
  type        = map(string)
  default     = {}
}

variable "deployment_mode" {
  description = "Deployment mode: only bootstrap is supported on GCP."
  type        = string
  default     = "bootstrap"
  validation {
    condition     = var.deployment_mode == "bootstrap"
    error_message = "deployment_mode must be 'bootstrap', 'proxy-only' is not supported on GCP."
  }
  validation {
    condition = var.deployment_mode != "bootstrap" || (
      (var.vpc_name != null && var.subnet_name != null) ||
      (var.vpc_name == null && var.subnet_name == null && var.subnet_cidr != null)
    )
    error_message = "bootstrap mode requires either vpc_name and subnet_name (to use existing networking) or subnet_cidr (to bootstrap networking)."
  }
}

variable "vpc_name" {
  description = "Name of existing VPC. If null in bootstrap mode, a new VPC is created."
  type        = string
  default     = null
  validation {
    condition     = var.vpc_name == null || var.subnet_name != null
    error_message = "When vpc_name is set, subnet_name must also be provided."
  }
}

variable "subnet_name" {
  description = "Name of existing subnet. If null in bootstrap mode, a new subnet is created. Requires vpc_name to be set."
  type        = string
  default     = null
}

variable "subnet_cidr" {
  description = "CIDR block for subnet when bootstrapping."
  type        = string
  default     = "10.0.1.0/24"
}

variable "psc_subnet_name" {
  description = "Name of existing Private Service Connect subnet (purpose PRIVATE_SERVICE_CONNECT) used by the service attachment. If null, a new subnet is created. Requires vpc_name to be set."
  type        = string
  default     = null
  validation {
    condition     = var.psc_subnet_name == null || var.vpc_name != null
    error_message = "When psc_subnet_name is set, vpc_name and subnet_name must also be provided."
  }
}

variable "psc_subnet_cidr" {
  description = "CIDR block for the Private Service Connect subnet when creating it."
  type        = string
  default     = "10.0.2.0/24"
}

variable "enable_nat_gateway" {
  description = "Whether to create a Cloud Router and Cloud NAT for outbound internet connectivity when bootstrapping."
  type        = bool
  default     = true
}

variable "instance_type" {
  description = "GCE machine type for dbx-proxy instances. Image architecture and boot disk type are derived from it."
  type        = string
  default     = "c4a-standard-2"
}

variable "image" {
  description = "Boot image for dbx-proxy instances. When null (default), the latest Ubuntu 24.04 LTS image matching instance_type's architecture is used. Set this to pin a specific image, e.g. a hardened/CIS golden image (must match instance_type's architecture and support cloud-init, gVNIC and the Google guest environment)."
  type        = string
  default     = null
}

variable "min_capacity" {
  description = "Minimum number of dbx-proxy instances."
  type        = number
  default     = 1
}

variable "max_capacity" {
  description = "Maximum number of dbx-proxy instances."
  type        = number
  default     = 1
}

variable "dbx_proxy_image_version" {
  description = "Docker image version for dbx-proxy."
  type        = string
  default     = "0.1.5"
}

variable "dbx_proxy_health_port" {
  description = "Port on which the dbx-proxy instances expose a TCP health check."
  type        = number
  default     = 8080
}

variable "dbx_proxy_max_connections" {
  description = "Override dbx-proxy maxconn (default derived from instance_type)."
  type        = number
  default     = null
}

variable "dbx_proxy_listener" {
  description = <<EOT
Logical dbx-proxy listener configuration.
Each listener defines a frontend port and a set of routes with destinations.
EOT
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
  default = []
  validation {
    condition     = alltrue([for listener in var.dbx_proxy_listener : listener.port != var.dbx_proxy_health_port])
    error_message = "dbx_proxy_health_port must not overlap with any dbx_proxy_listener port."
  }
}
