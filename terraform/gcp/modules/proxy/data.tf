data "google_compute_zones" "this" {
  project = var.project_id
  region  = var.region
}

data "google_compute_machine_types" "this" {
  for_each = toset(data.google_compute_zones.this.names)

  project = var.project_id
  zone    = each.value
  filter  = "name = \"${var.instance_type}\""
}

data "google_compute_image" "this" {
  count   = var.image == null ? 1 : 0
  project = "ubuntu-os-cloud"
  family  = local.architecture == "ARM64" ? "ubuntu-2404-lts-arm64" : "ubuntu-2404-lts-amd64"
}

data "cloudinit_config" "this" {
  gzip          = false
  base64_encode = false

  part {
    content_type = "text/cloud-config"
    content      = "#cloud-config\n${yamlencode(local.cloud_config)}"
  }
}
