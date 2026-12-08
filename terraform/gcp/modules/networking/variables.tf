variable "prefix" {
  description = "Prefix for all GCP resources created by this module."
  type        = string
}

variable "region" {
  description = "GCP region to deploy to."
  type        = string
}

variable "project_id" {
  description = "Project ID where the VPC and subnets reside."
  type        = string
}

variable "bootstrap_networking" {
  description = "Whether to bootstrap new networking resources."
  type        = bool
}

variable "vpc_name" {
  description = "Name of existing VPC. Used when not bootstrapping."
  type        = string
}

variable "subnet_name" {
  description = "Name of existing subnet. Used when not bootstrapping."
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR block for subnet when bootstrapping."
  type        = string
}

variable "psc_subnet_name" {
  description = "Name of existing Private Service Connect subnet. If null, a new subnet is created."
  type        = string
}

variable "psc_subnet_cidr" {
  description = "CIDR block for the Private Service Connect subnet when creating it."
  type        = string
}

variable "enable_nat_gateway" {
  description = "Whether to create a Cloud Router and Cloud NAT when bootstrapping."
  type        = bool
}
