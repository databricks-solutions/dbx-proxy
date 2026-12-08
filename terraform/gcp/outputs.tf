output "networking" {
  description = "All networking outputs: vpc_name, vpc_id, subnet_name, subnet_id, subnet_cidr, psc_subnet_id, psc_subnet_cidr, nat_gateway_name."
  value = {
    vpc_name         = module.networking.vpc_name
    vpc_id           = module.networking.vpc_id
    subnet_name      = module.networking.subnet_name
    subnet_id        = module.networking.subnet_id
    subnet_cidr      = module.networking.subnet_cidr
    psc_subnet_id    = module.networking.psc_subnet_id
    psc_subnet_cidr  = module.networking.psc_subnet_cidr
    nat_gateway_name = module.networking.nat_gateway_name
  }
}

output "load_balancer" {
  description = "All load balancer outputs: ilb_name, ilb_id, ilb_ip_address, ilb_backend_service_id, service_attachment_id, service_attachment_uri."
  value = {
    ilb_name               = module.load_balancer.ilb_name
    ilb_id                 = module.load_balancer.ilb_id
    ilb_ip_address         = module.load_balancer.ilb_ip_address
    ilb_backend_service_id = module.load_balancer.ilb_backend_service_id
    service_attachment_id  = module.load_balancer.service_attachment_id
    service_attachment_uri = module.load_balancer.service_attachment_uri
  }
}

output "proxy" {
  description = "All proxy outputs: service_account_email, mig_name, mig_id, dbx_proxy_cfg."
  value = {
    service_account_email = module.proxy.service_account_email
    mig_name              = module.proxy.mig_name
    mig_id                = module.proxy.mig_id
    dbx_proxy_cfg         = module.proxy.dbx_proxy_cfg
  }
}
