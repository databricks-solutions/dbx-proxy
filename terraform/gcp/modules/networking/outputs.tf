output "vpc_name" {
  description = "VPC name used by the deployment (created or existing)."
  value       = local.vpc_name
}

output "vpc_id" {
  description = "VPC self link used by the deployment (created or existing)."
  value       = local.vpc_id
}

output "subnet_name" {
  description = "Subnet name used by the deployment (created or existing)."
  value       = local.subnet_name
}

output "subnet_id" {
  description = "Subnet self link used by the deployment (created or existing)."
  value       = local.subnet_id
}

output "subnet_cidr" {
  description = "Subnet CIDR block used by the deployment (created or existing)."
  value       = local.subnet_cidr
}

output "psc_subnet_id" {
  description = "Private Service Connect subnet self link used by the deployment (created or existing)."
  value       = local.psc_subnet_id
}

output "psc_subnet_cidr" {
  description = "Private Service Connect subnet CIDR block used by the deployment (created or existing)."
  value       = local.psc_subnet_cidr
}

output "nat_gateway_name" {
  description = "Cloud NAT name if created; otherwise null."
  value       = length(google_compute_router_nat.this) > 0 ? google_compute_router_nat.this[0].name : null
}
