output "service_account_email" {
  description = "Email of the service account attached to dbx-proxy instances."
  value       = google_service_account.this.email
}

output "mig_name" {
  description = "Name of the managed instance group managing dbx-proxy instances."
  value       = google_compute_region_instance_group_manager.this.name
}

output "mig_id" {
  description = "ID of the managed instance group managing dbx-proxy instances."
  value       = google_compute_region_instance_group_manager.this.id
}

output "mig_instance_group" {
  description = "Instance group of the managed instance group, used as load balancer backend."
  value       = google_compute_region_instance_group_manager.this.instance_group
}

output "dbx_proxy_cfg" {
  description = "Rendered dbx-proxy config (dbx-proxy.cfg)."
  value       = module.common.dbx_proxy_cfg
}
