## GCP Terraform module: `dbx-proxy`

This module deploys `dbx-proxy` on Google Cloud, using an internal Network Load Balancer (passthrough) and a Private Service Connect (PSC) service attachment for Databricks Serverless private connectivity.

For common concepts (listener config, deployment modes, overall limitations), see the global module documentation in `terraform/README.md`.

#### Architecture

![GCP dbx-proxy architecture](../../resources/img/gcp-architecture.png)

This module provisions a regional internal Network Load Balancer (passthrough) with forwarding rules, a Private Service Connect service attachment for communication from Databricks serverless, and a regional managed instance group (MIG) of `dbx-proxy` instances in your VPC.
The MIG automatically spreads instances across all zones of the region that offer the selected machine type.
Optional bootstrap networking creates the VPC, subnets, and cloud router + cloud NAT when not provided.

---

### Quick start

In your existing Terraform stack, add:

```hcl
module "dbx_proxy" {
  source = "github.com/databricks-solutions/dbx-proxy//terraform/gcp?ref=v<release>"

  # GCP config
  project_id = "my-project"
  region     = "europe-west4"
  # networking_project_id = "my-host-project" # optional, defaults to project_id. Set if VPC/subnets live in a different project (Shared VPC).
  tags       = {}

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

After apply, use the output `load_balancer.service_attachment_uri` when creating Databricks private endpoint rules in your NCC. On GCP, the private endpoint rule can only be created in the Databricks account console, it's not available in the Databricks Terraform provider (yet).

Also, add a domain of your choice to the rule that you can use for troubleshooting.

Approve the pending connection on the service attachment in the Google Cloud console (**Network services → Private Service Connect → Published services**). Confirm the rule status changes to `ESTABLISHED`.

---

### GCP-specific variables


| Variable                | Type     | Default         | Description                                                                                                                                                                                                                                                                                                   |
| ----------------------- | -------: | --------------: | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `region`                | `string` | (required)      | GCP region to deploy to.                                                                                                                                                                                                                                                                                      |
| `project_id`            | `string` | (required)      | Project ID for dbx-proxy resources.                                                                                                                                                                                                                                                                           |
| `networking_project_id` | `string` | `null`          | Project ID where the existing VPC/subnets reside, e.g. a Shared VPC host project. Defaults to `project_id` if not set.                                                                                                                                                                                        |
| `vpc_name`              | `string` | `null`          | Existing VPC name. If `null` in `bootstrap`, a new VPC is created.                                                                                                                                                                                                                                            |
| `subnet_name`           | `string` | `null`          | Existing subnet name. Required when `vpc_name` is set.                                                                                                                                                                                                                                                        |
| `subnet_cidr`           | `string` | `"10.0.1.0/24"` | Subnet CIDR (only used when bootstrapping).                                                                                                                                                                                                                                                                   |
| `psc_subnet_name`       | `string` | `null`          | Existing Private Service Connect subnet name (purpose `PRIVATE_SERVICE_CONNECT`). If `null`, a new subnet is created.                                                                                                                                                                                         |
| `psc_subnet_cidr`       | `string` | `"10.0.2.0/24"` | Private Service Connect subnet CIDR (only used when creating the subnet).                                                                                                                                                                                                                                     |
| `image`                 | `string` | `null`          | Boot image for dbx-proxy instances. When `null`, the latest Ubuntu 24.04 LTS image matching `instance_type`'s architecture is used. Set to pin a specific image, e.g. a hardened/CIS golden image (must match `instance_type`'s architecture and support cloud-init, gVNIC and the Google guest environment). |


Common variables are documented in `terraform/README.md`.

---

### Outputs

- `networking`: object with
  - `vpc_name`
  - `vpc_id`
  - `subnet_name`
  - `subnet_id`
  - `subnet_cidr`
  - `psc_subnet_id`
  - `psc_subnet_cidr`
  - `nat_gateway_name`

- `load_balancer`: object with
  - `ilb_name`
  - `ilb_id`
  - `ilb_ip_address`
  - `ilb_backend_service_id`
  - `service_attachment_id`
  - `service_attachment_uri`

- `proxy`: object with
  - `service_account_email`
  - `mig_name`
  - `mig_id`
  - `dbx_proxy_cfg`

---

### Notes for GCP users

- When using existing networking (`vpc_name`/`subnet_name`), set `networking_project_id` if the VPC lives in a different project (Shared VPC). A Private Service Connect subnet is created in the VPC unless `psc_subnet_name` is provided.
  Traffic from Databricks (the Private Service Connect subnet) is limited to the listener and health ports by firewall rules with priority 900 (allow) and 910 (deny), also when other rules in the VPC allow more. Rules with a lower priority number take precedence.
- PSC Connections from Databricks are approved manually in the Google Cloud console. Approvals update the accept list of the service attachment; the module ignores these changes so they are not reverted on the next apply.
  Unlike on AWS/Azure, approving in the console accepts the whole consumer project (the Databricks serverless project of the region) instead of a single endpoint: further PSC endpoints from that project are accepted automatically, up to the connection limit. Set the connection limit to the number of expected endpoints, treat the service attachment URI as confidential and review connected endpoints regularly.
- Multi availability-zone resilience requires `max_capacity >= 2`; the managed instance group balances instances over all zones of the region offering `instance_type`. In GCP a subnet spans multiple availability-zones, therefore a single subnet is sufficient.
- The default `instance_type` `c4a-standard-2` (arm64) is not available in all regions. Choose another machine type, e.g. `e2-standard-2`, in that case.
- Domains of private endpoint rules must not use private-use TLDs (`.internal`, `.localhost`, `.test`) on GCP.
- Resources are named `[<prefix>-]dbxp-<random>-<resource>`. `prefix` is optional and can have at most 12 characters (lowercase letters, digits and hyphens, starting with a letter).
