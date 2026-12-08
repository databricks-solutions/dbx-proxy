resource "google_compute_router" "this" {
  count = var.bootstrap_networking && var.enable_nat_gateway ? 1 : 0

  name    = "${var.prefix}-router"
  project = var.project_id
  region  = var.region
  network = local.vpc_id
}

resource "google_compute_router_nat" "this" {
  count = var.bootstrap_networking && var.enable_nat_gateway ? 1 : 0

  name    = "${var.prefix}-nat"
  project = var.project_id
  region  = var.region
  router  = google_compute_router.this[0].name

  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = local.subnet_id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
}
