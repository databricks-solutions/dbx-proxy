resource "google_compute_network" "this" {
  count = var.bootstrap_networking ? 1 : 0

  name                    = "${var.prefix}-vpc"
  project                 = var.project_id
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "this" {
  count = var.bootstrap_networking ? 1 : 0

  name                     = "${var.prefix}-sn"
  project                  = var.project_id
  region                   = var.region
  network                  = local.vpc_id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true
}

# Subnet used by the service attachment to NAT traffic from Databricks serverless
resource "google_compute_subnetwork" "psc" {
  count = var.psc_subnet_name == null ? 1 : 0

  name          = "${var.prefix}-sn-psc"
  project       = var.project_id
  region        = var.region
  network       = local.vpc_id
  ip_cidr_range = var.psc_subnet_cidr
  purpose       = "PRIVATE_SERVICE_CONNECT"
}
