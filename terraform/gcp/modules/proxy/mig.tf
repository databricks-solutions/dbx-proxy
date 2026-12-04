resource "google_compute_firewall" "this" {
  name        = "${var.prefix}-fw"
  project     = var.networking_project_id
  network     = var.vpc_id
  description = "Databricks to ILB to dbx-proxy listeners and health check"
  direction   = "INGRESS"
  priority    = 900

  source_ranges           = distinct([var.subnet_cidr, var.psc_subnet_cidr])
  target_service_accounts = [google_service_account.this.email]

  allow {
    protocol = "tcp"
    ports    = [for p in local.ingress_ports : tostring(p)]
  }
}

# The ILB forwards all ports, therefore deny any other traffic from Databricks (PSC subnet),
# also when other firewall rules in the VPC would allow it (e.g. default-allow-ssh).
resource "google_compute_firewall" "deny" {
  name        = "${var.prefix}-fw-deny"
  project     = var.networking_project_id
  network     = var.vpc_id
  description = "Deny all other traffic from Databricks to dbx-proxy"
  direction   = "INGRESS"
  priority    = 910

  source_ranges           = [var.psc_subnet_cidr]
  target_service_accounts = [google_service_account.this.email]

  deny {
    protocol = "all"
  }
}

resource "google_compute_firewall" "health" {
  name        = "${var.prefix}-fw-health"
  project     = var.networking_project_id
  network     = var.vpc_id
  description = "Google Cloud health checks to dbx-proxy health check"
  direction   = "INGRESS"

  source_ranges           = ["35.191.0.0/16", "130.211.0.0/22"]
  target_service_accounts = [google_service_account.this.email]

  allow {
    protocol = "tcp"
    ports    = [tostring(var.dbx_proxy_health_port)]
  }
}

resource "google_compute_firewall" "egress" {
  name        = "${var.prefix}-fw-egress"
  project     = var.networking_project_id
  network     = var.vpc_id
  description = "Allow all egress for dbx-proxy instances"
  direction   = "EGRESS"

  destination_ranges      = ["0.0.0.0/0"]
  target_service_accounts = [google_service_account.this.email]

  allow {
    protocol = "all"
  }
}

# Service account for dbx-proxy instances (no roles, extend as needed)
resource "google_service_account" "this" {
  account_id   = var.service_account_id
  display_name = "${var.prefix}-sa"
  project      = var.project_id
}

# Instance template for dbx-proxy instances
resource "google_compute_instance_template" "this" {
  name_prefix  = "${substr(var.prefix, 0, 32)}-it-" # max. 37 characters
  project      = var.project_id
  machine_type = var.instance_type

  disk {
    boot         = true
    auto_delete  = true
    source_image = var.image != null ? var.image : data.google_compute_image.this[0].self_link
    disk_type    = local.boot_disk_type
    labels       = var.tags
  }

  network_interface {
    subnetwork = var.subnet_id
    nic_type   = "GVNIC"
  }

  # Cloud-init user data that writes config/compose and bootstraps Docker + docker-compose
  metadata = {
    "user-data"              = data.cloudinit_config.this.rendered
    "block-project-ssh-keys" = "true"
    "enable-oslogin"         = "true"
  }

  service_account {
    email  = google_service_account.this.email
    scopes = ["cloud-platform"]
  }

  labels = var.tags

  lifecycle {
    create_before_destroy = true
  }
}

# Regional managed instance group for dbx-proxy instances. Zones can't be changed in place,
# therefore the name includes a zone hash to replace the MIG without downtime.
resource "google_compute_region_instance_group_manager" "this" {
  name               = "${var.prefix}-mig-${substr(sha1(join(",", local.zones)), 0, 6)}"
  base_instance_name = "${var.prefix}-vm"
  project            = var.project_id
  region             = var.region

  distribution_policy_zones = local.zones
  target_size               = var.max_capacity
  wait_for_instances        = true

  version {
    instance_template = google_compute_instance_template.this.self_link_unique
  }

  auto_healing_policies {
    health_check      = var.ilb_health_check_id
    initial_delay_sec = 300
  }

  # Rolling update, creating new instances before removing old ones. Regional MIGs require
  # a fixed surge of at least the number of zones.
  update_policy {
    type                         = "PROACTIVE"
    minimal_action               = "REPLACE"
    instance_redistribution_type = "PROACTIVE"
    replacement_method           = "SUBSTITUTE"
    max_surge_fixed              = length(local.zones)
    max_unavailable_fixed        = 0
  }

  # Rollouts replace up to one instance per zone at a time, including connection draining
  timeouts {
    create = "30m"
    update = "60m"
  }

  lifecycle {
    create_before_destroy = true

    precondition {
      condition     = length(local.zones) > 0
      error_message = "instance_type ${var.instance_type} is not available in region ${var.region}."
    }
  }
}
