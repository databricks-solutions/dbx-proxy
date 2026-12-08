variable "prefix" {
  description = "Prefix for all AWS resources created by this module (lowercase letters, digits and hyphens, max. 12 characters)."
  type        = string
  default     = null
  validation {
    condition     = var.prefix == null || can(regex("^[a-z][-a-z0-9]{0,11}$", var.prefix))
    error_message = "prefix must start with a lowercase letter, contain only lowercase letters, digits and hyphens, and be at most 12 characters long."
  }
}

variable "region" {
  type        = string
  description = "The AWS region to deploy to"
}

variable "tags" {
  description = "Additional tags to apply to all resources created by this module."
  type        = map(string)
  default     = {}
}

variable "deployment_mode" {
  description = "Deployment mode: bootstrap or proxy-only."
  type        = string
  default     = "bootstrap"
  validation {
    condition     = contains(["bootstrap", "proxy-only"], var.deployment_mode)
    error_message = "deployment_mode must be one of: 'bootstrap', 'proxy-only'."
  }
  validation {
    condition = var.deployment_mode != "bootstrap" || (
      (var.vpc_id != null && length(var.subnet_ids) > 0) ||
      (var.vpc_id == null && length(var.subnet_cidrs) > 0)
    )
    error_message = "bootstrap mode requires either vpc_id and subnet_ids (to use existing networking) or vpc_cidr and subnet_cidrs (to bootstrap networking)."
  }
  validation {
    condition     = var.deployment_mode != "proxy-only" || (var.vpc_id != null && length(var.subnet_ids) > 0)
    error_message = "proxy-only mode requires vpc_id and subnet_ids (to use existing networking)."
  }
  validation {
    condition     = var.deployment_mode != "proxy-only" || var.nlb_arn != null
    error_message = "proxy-only mode requires nlb_arn (to attach listeners/target groups to an existing NLB)."
  }
}

variable "vpc_id" {
  description = "ID of the VPC in which to deploy the dbx-proxy instances. If null, a new VPC will be bootstrapped."
  type        = string
  default     = null
  validation {
    condition     = var.vpc_id != null || length(var.subnet_ids) == 0
    error_message = "When vpc_id is set, subnet_ids must also be provided."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC when bootstrapping a VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_ids" {
  description = "List of subnet IDs for the dbx-proxy instance and NLB. If empty, new subnets will be created."
  type        = list(string)
  default     = []
}

variable "subnet_cidrs" {
  description = "CIDR blocks for subnets when bootstrapping a VPC."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "nat_subnet_cidr" {
  description = "CIDR block for the public subnet used by the NAT gateway when creating a VPC."
  type        = string
  default     = "10.0.0.0/24"
}

variable "enable_nat_gateway" {
  description = "Whether to create an Internet Gateway and NAT Gateway for outbound internet connectivity when creating a new VPC."
  type        = bool
  default     = true
}

variable "nlb_arn" {
  description = "Existing Network Load Balancer ARN to attach listeners/target groups to in proxy-only mode."
  type        = string
  default     = null
}

variable "instance_type" {
  description = "EC2 instance type for dbx-proxy instances. Must be a Graviton (arm64) type unless ami_id overrides the default arm64 AMI."
  type        = string
  default     = "t4g.medium"
}

variable "ami_id" {
  description = "AMI ID for dbx-proxy instances. When null (default), the latest Amazon Linux 2023 arm64 AMI is resolved from SSM. Set this to pin a specific image, e.g. a hardened/CIS golden AMI (must match instance_type's architecture)."
  type        = string
  default     = null
}

variable "max_instance_lifetime" {
  description = "Maximum lifetime, in seconds, of dbx-proxy instances before the Auto Scaling group replaces them (rolling onto the current AMI). 0 (default) disables age-based replacement. AWS requires 0 or a value between 86400 (1 day) and 31536000 (1 year)."
  type        = number
  default     = 0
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

variable "allowed_principals" {
  description = <<EOT
IAM principal ARNs allowed to create an interface endpoint to the PrivateLink VPC endpoint service.
When null (default), the AWS commercial Databricks serverless private-connectivity role for var.region is
used: arn:aws:iam::565502421330:role/private-connectivity-role-<region>. Set this to target other
deployments, for example AWS GovCloud:
  - GovCloud (Civilian): ["arn:aws-us-gov:iam::347038500609:role/private-connectivity-role-us-gov-west-1"]
  - GovCloud (DoD):      ["arn:aws-us-gov:iam::347034940029:role/private-connectivity-role-us-gov-west-1"]
Use ["*"] to allow any principal.
EOT
  type        = list(string)
  default     = null
}
