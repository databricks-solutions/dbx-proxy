## Azure Terraform module: `dbx-proxy`

This module deploys `dbx-proxy` on Azure, using an internal Standard Load Balancer and a Private Link Service for Databricks Serverless private connectivity.

For common concepts (listener config, deployment modes, overall limitations), see the global module documentation in `terraform/README.md`.

#### Architecture

![Azure dbx-proxy architecture](../../resources/img/azure-architecture.png)

This module provisions a private Standard Load Balancer with a backend pool and probe, a Private Link Service for private communication from Databricks serverless, and a VM scale set of `dbx-proxy` instances in your VNet.
The VM scale set will automatically span multiple availability-zones for robustness.
Optional bootstrap networking creates the VNet, subnet, and NAT gateway when not provided.

---

### Quick start

In your existing Terraform stack, add:

```hcl
module "dbx_proxy" {
  source = "github.com/databricks-solutions/dbx-proxy//terraform/azure?ref=v<release>"

  # Azure config
  location       = "westeurope"
  resource_group            = "rg-dbx-proxy"  # optional in bootstrap mode
  # networking_resource_group = "rg-networking" # optional, defaults to resource_group. Set if VNet/subnet live in a different RG.
  tags           = {}

  # dbx-proxy config
  dbx_proxy_image_version = "<release>"
  dbx_proxy_health_port   = 8080
  dbx_proxy_listener      = []
}
```

Make sure to replace `<release>` with the actual release version!

Then run:

```bash
terraform init
terraform apply
```

After apply, use the output `load_balancer.private_link_service_alias` when creating Databricks private endpoint rules in your NCC. Also, add a domain of your choice as private endpoint rule on your NCC that you can use for troubleshooting.

---

### Azure-specific variables

| Variable | Type | Default | Description |
|---|---:|---:|---|
| `location` | `string` | (required) | Azure region to deploy to. |
| `resource_group` | `string` | `null` | Resource group name for proxy resources. Required in `proxy-only` mode. If `null` in `bootstrap`, a new one is created. |
| `networking_resource_group` | `string` | `null` | Resource group where the existing VNet/subnet reside. Defaults to `resource_group` if not set. Required (or `resource_group`) when using existing networking. |
| `vnet_name` | `string` | `null` | Existing VNet name. If `null` in `bootstrap`, a new VNet is created. |
| `subnet_name` | `string` | `null` | Existing subnet name. If empty in `bootstrap`, a new subnet is created. |
| `vnet_cidr` | `string` | `"10.0.0.0/16"` | VNet CIDR (only used when bootstrapping). |
| `subnet_cidr` | `string` | `"10.0.1.0/24"` | Subnet CIDR (only used when bootstrapping). |
| `slb_name` | `string` | `null` | Existing Load Balancer name. Required in `proxy-only` mode. |
| `image` | `string` | `null` | Image resource ID for dbx-proxy instances. When `null`, the latest Ubuntu 24.04 LTS arm64 image is used. Set to pin a specific image, e.g. a hardened/CIS golden image (must match `instance_type`'s architecture and support cloud-init). |

Common variables are documented in `terraform/README.md`.

---

### Outputs

- `resource_group`: name of the resource group used

- `networking`: object with
  - `vnet_name`
  - `vnet_cidr`
  - `subnet_id`
  - `subnet_name`
  - `subnet_cidr`
  - `nat_gateway_name`
  - `nat_gateway_id`

- `load_balancer`: object with
  - `slb_name`
  - `slb_id`
  - `slb_backend_pool_id`
  - `private_link_service_id`
  - `private_link_service_alias`

- `proxy`: object with
  - `nsg_id`
  - `vmss_name`
  - `vmss_id`
  - `dbx_proxy_cfg`

---

### Notes for Azure users

- When using existing networking (`vnet_name`/`subnet_name`), either `resource_group` or `networking_resource_group` must be set for the VNet/subnet lookup. Use `networking_resource_group` when the networking lives in a different resource group than the proxy resources. If `resource_group` is `null` in `bootstrap` mode, a new one is created for the proxy resources.
- Multi availability-zone resilience requires a zonal region and `min_capacity >= 2`; the VM scale set balances VMs over the available zones.
- In Azure a subnet spans multiple availability-zones, therefore a single subnet is sufficient. In `proxy-only` mode, you are responsible to provide a subnet. In `bootstrap` mode, a default subnet is created.
- An existing subnet must have private link service network policies disabled (`private_link_service_network_policies_enabled = false`); the module only sets this for subnets it creates.
- The load balancer frontend and the NAT gateway are created without availability zones. A zone outage can therefore affect them, unlike the VM scale set, which spans zones.
- `terraform apply` waits until a rolling upgrade of the VM scale set has completed (about 10 minutes for 2 instances), unlike on AWS and GCP, where updates continue in the background.
- The Private Link Service doesn't restrict visibility: anyone who knows its alias can request a connection. Connections still need your approval in the Azure portal; treat the alias as confidential.
