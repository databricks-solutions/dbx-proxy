locals {
  prefix = var.prefix == null ? "dbx-proxy-${random_string.this.result}" : "${var.prefix}-dbx-proxy-${random_string.this.result}"

  tags = merge(
    {
      "Component" = local.prefix
      "ManagedBy" = "terraform"
    },
    var.tags,
  )

  # GCP labels only allow lowercase letters, digits, underscores and hyphens (max. 63 characters)
  labels = {
    for k, v in local.tags : substr(replace(lower(k), "/[^a-z0-9_-]/", "_"), 0, 63) => substr(replace(lower(v), "/[^a-z0-9_-]/", "_"), 0, 63)
  }

  # service account IDs are limited to 30 characters
  service_account_id = "dbx-proxy-${random_string.this.result}"

  networking_project_id = var.networking_project_id != null ? var.networking_project_id : var.project_id

  bootstrap_networking = var.deployment_mode == "bootstrap" && (var.vpc_name == null && var.subnet_name == null)

  vpc_id          = module.networking.vpc_id
  subnet_id       = module.networking.subnet_id
  subnet_cidr     = module.networking.subnet_cidr
  psc_subnet_id   = module.networking.psc_subnet_id
  psc_subnet_cidr = module.networking.psc_subnet_cidr

  ilb_health_check_id = module.load_balancer.ilb_health_check_id
  mig_instance_group  = module.proxy.mig_instance_group
}
