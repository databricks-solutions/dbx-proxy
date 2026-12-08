data "azurerm_location" "current" {
  location = var.location
}

# Resolve the latest image version at plan time, so new image releases roll out on the next apply
data "azurerm_platform_image" "this" {
  count     = var.image == null ? 1 : 0
  location  = var.location
  publisher = "canonical"
  offer     = "ubuntu-24_04-lts"
  sku       = "server-arm64"
}

data "cloudinit_config" "this" {
  gzip          = true
  base64_encode = true

  part {
    content_type = "text/cloud-config"
    content      = "#cloud-config\n${yamlencode(local.cloud_config)}"
  }
}
