# Private Service Connect service attachment for Databricks
resource "google_compute_service_attachment" "this" {
  name    = "${var.prefix}-psc"
  project = var.project_id
  region  = var.region

  connection_preference = "ACCEPT_MANUAL"
  enable_proxy_protocol = false
  nat_subnets           = [var.psc_subnet_id]
  target_service        = google_compute_forwarding_rule.this.id

  # Accepting/rejecting connections in the Google Cloud console updates these lists,
  # ignore them to not revert approvals on the next apply.
  lifecycle {
    ignore_changes = [
      consumer_accept_lists,
      consumer_reject_lists,
    ]
  }
}
