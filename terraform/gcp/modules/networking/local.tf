locals {
  vpc_name = var.bootstrap_networking ? google_compute_network.this[0].name : data.google_compute_network.this[0].name
  vpc_id   = var.bootstrap_networking ? google_compute_network.this[0].self_link : data.google_compute_network.this[0].self_link

  subnet_name = var.bootstrap_networking ? google_compute_subnetwork.this[0].name : data.google_compute_subnetwork.this[0].name
  subnet_id   = var.bootstrap_networking ? google_compute_subnetwork.this[0].self_link : data.google_compute_subnetwork.this[0].self_link
  subnet_cidr = var.bootstrap_networking ? google_compute_subnetwork.this[0].ip_cidr_range : data.google_compute_subnetwork.this[0].ip_cidr_range

  psc_subnet_id   = var.psc_subnet_name != null ? data.google_compute_subnetwork.psc[0].self_link : google_compute_subnetwork.psc[0].self_link
  psc_subnet_cidr = var.psc_subnet_name != null ? data.google_compute_subnetwork.psc[0].ip_cidr_range : google_compute_subnetwork.psc[0].ip_cidr_range
}
