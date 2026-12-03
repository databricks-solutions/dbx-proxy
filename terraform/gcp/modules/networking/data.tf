data "google_compute_network" "this" {
  count   = var.bootstrap_networking ? 0 : 1
  name    = var.vpc_name
  project = var.project_id
}

data "google_compute_subnetwork" "this" {
  count   = var.bootstrap_networking ? 0 : 1
  name    = var.subnet_name
  region  = var.region
  project = var.project_id
}

data "google_compute_subnetwork" "psc" {
  count   = var.psc_subnet_name != null ? 1 : 0
  name    = var.psc_subnet_name
  region  = var.region
  project = var.project_id
}
