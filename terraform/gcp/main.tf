resource "random_string" "this" {
  special = false
  upper   = false
  length  = 10
}

module "networking" {
  source = "./modules/networking"

  bootstrap_networking = local.bootstrap_networking

  prefix     = local.prefix
  region     = var.region
  project_id = local.networking_project_id

  vpc_name = var.vpc_name

  subnet_name = var.subnet_name
  subnet_cidr = var.subnet_cidr

  psc_subnet_name = var.psc_subnet_name
  psc_subnet_cidr = var.psc_subnet_cidr

  enable_nat_gateway = var.enable_nat_gateway
}

# no module depends_on: the load balancer uses the proxy instance group, the proxy uses the load balancer health check
module "load_balancer" {
  source = "./modules/load-balancer"

  prefix     = local.prefix
  region     = var.region
  project_id = var.project_id
  tags       = local.labels

  vpc_id             = local.vpc_id
  subnet_id          = local.subnet_id
  psc_subnet_id      = local.psc_subnet_id
  mig_instance_group = local.mig_instance_group

  dbx_proxy_health_port = var.dbx_proxy_health_port
  dbx_proxy_listener    = var.dbx_proxy_listener
}

module "proxy" {
  source = "./modules/proxy"

  prefix                = local.prefix
  region                = var.region
  project_id            = var.project_id
  networking_project_id = local.networking_project_id
  tags                  = local.labels

  service_account_id = local.service_account_id

  vpc_id              = local.vpc_id
  subnet_id           = local.subnet_id
  subnet_cidr         = local.subnet_cidr
  psc_subnet_cidr     = local.psc_subnet_cidr
  ilb_health_check_id = local.ilb_health_check_id

  instance_type = var.instance_type
  image         = var.image
  max_capacity  = var.max_capacity

  dbx_proxy_image_version   = var.dbx_proxy_image_version
  dbx_proxy_health_port     = var.dbx_proxy_health_port
  dbx_proxy_max_connections = var.dbx_proxy_max_connections
  dbx_proxy_listener        = var.dbx_proxy_listener
}
