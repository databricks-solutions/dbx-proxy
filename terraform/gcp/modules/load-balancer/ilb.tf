# Internal passthrough Network Load Balancer for Databricks Serverless → dbx-proxy
resource "google_compute_region_health_check" "health" {
  name    = "${var.prefix}-ilb-hc"
  project = var.project_id
  region  = var.region

  check_interval_sec  = 10
  healthy_threshold   = 3
  unhealthy_threshold = 3

  http_health_check {
    port         = var.dbx_proxy_health_port
    request_path = "/status"
  }
}

resource "google_compute_region_backend_service" "this" {
  name    = "${var.prefix}-ilb-bs"
  project = var.project_id
  region  = var.region

  protocol              = "TCP"
  load_balancing_scheme = "INTERNAL"
  network               = var.vpc_id
  health_checks         = [google_compute_region_health_check.health.id]

  backend {
    group          = var.mig_instance_group
    balancing_mode = "CONNECTION"
  }
}

resource "google_compute_forwarding_rule" "this" {
  name    = "${var.prefix}-ilb"
  project = var.project_id
  region  = var.region

  load_balancing_scheme = "INTERNAL"
  backend_service       = google_compute_region_backend_service.this.id
  ip_protocol           = "TCP"
  network               = var.vpc_id
  subnetwork            = var.subnet_id

  # Ports of forwarding rules can't be changed, therefore all ports are forwarded
  # (restricted by firewall rules) to keep the service attachment stable on listener changes.
  all_ports = true

  labels = var.tags
}
