output "ilb_name" {
  description = "Name of the internal load balancer (forwarding rule)."
  value       = google_compute_forwarding_rule.this.name
}

output "ilb_id" {
  description = "ID of the internal load balancer (forwarding rule)."
  value       = google_compute_forwarding_rule.this.id
}

output "ilb_ip_address" {
  description = "IP address of the internal load balancer."
  value       = google_compute_forwarding_rule.this.ip_address
}

output "ilb_backend_service_id" {
  description = "ID of the internal load balancer backend service."
  value       = google_compute_region_backend_service.this.id
}

output "ilb_health_check_id" {
  description = "ID of the health check."
  value       = google_compute_region_health_check.health.id
}

output "service_attachment_id" {
  description = "Self link of the Private Service Connect service attachment."
  value       = google_compute_service_attachment.this.self_link
}

output "service_attachment_uri" {
  description = "URI of the Private Service Connect service attachment, used for Databricks private endpoint rules."
  value       = google_compute_service_attachment.this.id
}
