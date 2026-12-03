locals {

  # zones of the region offering instance_type
  zones        = sort([for zone, mt in data.google_compute_machine_types.this : zone if length(mt.machine_types) > 0])
  machine_type = length(local.zones) > 0 ? data.google_compute_machine_types.this[local.zones[0]].machine_types[0] : null
  architecture = local.machine_type != null ? local.machine_type.architecture : null

  # machine series without Persistent Disk support
  hyperdisk_only_series = ["c4", "c4a", "c4d", "n4", "n4a", "n4d", "h4d", "m4", "x4"]
  boot_disk_type        = contains(local.hyperdisk_only_series, split("-", var.instance_type)[0]) ? "hyperdisk-balanced" : "pd-balanced"

  dbx_proxy_max_connections_by_cpu = local.machine_type != null ? local.machine_type.guest_cpus * 4000 : 0     # assumes rather conservative 4000 connections per vCPU
  dbx_proxy_max_connections_by_mem = local.machine_type != null ? floor(local.machine_type.memory_mb * 50) : 0 # assumes 1MiB / 50 ~= 20 KB per connection
  dbx_proxy_max_connections = var.dbx_proxy_max_connections != null ? var.dbx_proxy_max_connections : max(
    2000,
    min(local.dbx_proxy_max_connections_by_cpu, local.dbx_proxy_max_connections_by_mem),
  ) # floor at 2000 to avoid tiny defaults at small instances

  ingress_ports = distinct(concat([for l in var.dbx_proxy_listener : l.port], [var.dbx_proxy_health_port]))

  cloud_config = {
    write_files = [
      {
        path        = "/dbx-proxy/conf/dbx-proxy.cfg"
        owner       = "root:root"
        permissions = "0644"
        content     = module.common.dbx_proxy_cfg
      },
      {
        path        = "/dbx-proxy/docker-compose.yaml"
        owner       = "root:root"
        permissions = "0644"
        content     = module.common.docker_compose
      },
      {
        path        = "/etc/systemd/system/dbx-proxy.service"
        owner       = "root:root"
        permissions = "0644"
        content     = <<-EOT
        [Unit]
        Description=dbx-proxy (docker compose)
        Requires=docker.service
        After=docker.service network-online.target
        Wants=network-online.target

        [Service]
        Type=oneshot
        RemainAfterExit=yes
        WorkingDirectory=/dbx-proxy
        ExecStart=/usr/bin/docker compose --file /dbx-proxy/docker-compose.yaml up --detach
        ExecStop=/usr/bin/docker compose --file /dbx-proxy/docker-compose.yaml down
        TimeoutStartSec=0

        [Install]
        WantedBy=multi-user.target
        EOT
      },
    ]
    runcmd = [
      [
        "bash",
        "-c",
        "set -euxo pipefail; sudo dnf update -y || sudo yum update -y || sudo apt-get update -y",
      ],
      [
        "bash",
        "-c",
        "set -euxo pipefail; (sudo dnf install -y docker || sudo yum install -y docker || sudo apt-get install -y docker.io)",
      ],
      [
        "bash",
        "-c",
        "set -euxo pipefail; sudo systemctl enable docker; sudo systemctl start docker",
      ],
      [
        "bash",
        "-c",
        "set -euxo pipefail; sudo mkdir -p /usr/libexec/docker/cli-plugins; sudo curl -sSL \"https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$(uname -m)\" -o /usr/libexec/docker/cli-plugins/docker-compose; sudo chmod +x /usr/libexec/docker/cli-plugins/docker-compose; sudo systemctl restart docker",
      ],
      [
        "bash",
        "-c",
        "set -euxo pipefail; sudo systemctl daemon-reload; sudo systemctl enable --now dbx-proxy.service",
      ],
    ]
  }
}
