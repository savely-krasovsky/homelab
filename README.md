# (Not So) Experimental Homelab

Fedora CoreOS on Proxmox with Podman Quadlets managed by OpenTofu.
Applications run rootless under `homelab`. Falco runs as a system service.
Adapt storage, networking and accounts before using this configuration elsewhere.

## Architecture

```mermaid
flowchart TB
    tofu["OpenTofu"]
    gatus["Gatus on a separate VPS"]

    subgraph host["Proxmox host"]
        pve["Proxmox VE"]
        fcos["Fedora CoreOS VM<br/>Quadlet applications"]
        pbs["Proxmox Backup Server VM"]

        pve -->|VM and ZFS storage| fcos
        pve -->|Disk and file backups| pbs
    end

    tofu -. Provisions VM .-> pve
    tofu -. Deploys apps over SSH .-> fcos
    gatus -->|Availability checks| fcos
    pbs -->|S3| cloud["Backblaze B2 and Storj"]
```

Traefik, Alloy, Victoria and Grafana run alongside the other Quadlet applications.
Traefik sends telemetry to Alloy.
Victoria also receives metrics and logs from PVE and PBS.

## Layout

- Fedora CoreOS VM and first-boot configuration in [fcos.tf](fcos.tf) and [butane/](butane/).
- Application deployments and Quadlets in [deployment.tf](deployment.tf) and [configs/](configs/).
- Operational guides for [storage and backups](docs/storage.md), [external Gatus](docs/gatus.md)
  and the [IPFS blog mirror](docs/ipfs.md).

## Services

### Personal productivity

| Service | Purpose |
| --- | --- |
| [Actual Budget](configs/containers/systemd/actual-budget.container.tftpl) | Personal budgeting |
| [Glance](configs/glance/) | Homelab start page |
| [Karakeep](configs/containers/systemd/karakeep/) | Bookmark management and web archiving |
| [Miniflux](configs/containers/systemd/miniflux/) | RSS and Atom feed reader |
| [Nogon](configs/containers/systemd/nogon/) | Search for previously visited web pages |
| [Outline](configs/containers/systemd/outline/) | Collaborative wiki and knowledge base |
| [SilverBullet](configs/containers/systemd/silverbullet.container.tftpl) | Personal Markdown notes and wiki |

### Files, photos and media

| Service | Purpose |
| --- | --- |
| [Gopeed](configs/containers/systemd/gopeed.container.tftpl) | Download manager |
| [Immich](configs/containers/systemd/immich/) | Photo and video backup and browsing |
| [OpenCloud](configs/containers/systemd/opencloud/) | File sync, sharing and collaborative editing with Collabora |
| [Plex](configs/containers/systemd/plex.container.tftpl) | Media streaming |
| [qBittorrent](configs/containers/systemd/qbittorrent.container.tftpl) | BitTorrent client |
| [Stash](configs/containers/systemd/stash.container.tftpl) | Media catalog and browser |

### Messaging, email and social

| Service | Purpose |
| --- | --- |
| [DavMail](configs/containers/systemd/davmail/) | Exchange gateway for mail, calendars and contacts |
| [Element Admin](configs/containers/systemd/element-admin.container.tftpl) | Web console for Matrix administration |
| [Element Call](configs/containers/systemd/element-call.container.tftpl) | Web app for Matrix voice and video calls |
| [Element Web](configs/containers/systemd/element-web.container.tftpl) | Matrix web client |
| [Forward Info Bot](configs/containers/systemd/forward-info-bot.container.tftpl) | Telegram bot for inspecting forwarded messages |
| [Masked Email Bot](configs/containers/systemd/masked-email-bot.container.tftpl) | Telegram bot for masked email aliases |
| [Matrix](configs/containers/systemd/matrix/) | Synapse homeserver and Matrix Authentication Service |
| [MatrixRTC](configs/containers/systemd/matrix-rtc/) | LiveKit media and authorization backend for Matrix calls |
| [Tranquil PDS](configs/containers/systemd/tranquil-pds/) | Personal Data Server for AT Protocol |

### Web publishing

| Service | Purpose |
| --- | --- |
| [Blog](configs/sws/blog.toml.tftpl) | Static blog hosting |
| [GoatCounter](configs/containers/systemd/goatcounter/) | Website analytics |
| [IPFS (Kubo)](configs/containers/systemd/ipfs/) | Publishes the blog mirror over IPFS and IPNS |
| [Remark42](configs/containers/systemd/remark42.container.tftpl) | Blog comments |
| [Static Web Server](configs/containers/systemd/static-web-server.container.tftpl) | Static files and map tiles for Immich |

### Developer tools and AI

| Service | Purpose |
| --- | --- |
| [agentgateway](configs/agentgateway/) | Shared gateway for MCP servers |
| [MCP Telegram](configs/containers/systemd/mcp-telegram/) | MCP server for Telegram |
| [Open WebUI](configs/containers/systemd/open-webui/) | Web chat interface for language models |
| [Opengist](configs/containers/systemd/opengist.container.tftpl) | Git-backed snippet sharing |
| [Tangled Knot](configs/containers/systemd/tangled.container.tftpl) | Git repository hosting for Tangled |

### Networking and access

| Service | Purpose |
| --- | --- |
| [CrowdSec](configs/containers/systemd/crowdsec/) | Intrusion detection and IP blocking via Traefik |
| [Falco](configs/containers/systemd/falco.container) | Runtime detection on the FCOS VM using modern eBPF |
| [Falcosidekick UI](configs/containers/systemd/falcosidekick/) | Search recent Falco events behind Pocket ID |
| [OAuth2 Proxy](configs/containers/systemd/oauth2-proxy/) | Browser sign-in for Traefik-protected services |
| [Pocket ID](configs/containers/systemd/pocket-id.container.tftpl) | Passkey sign-in and OpenID Connect provider |
| [Remnawave](configs/containers/systemd/remnawave/) | Proxy management panel and subscription page |
| [SOCKS5 proxy](configs/containers/systemd/socks5.container.tftpl) | Authenticated SOCKS5 proxy via 3proxy |
| [step-ca](configs/containers/systemd/step-ca.container.tftpl) | Private certificate authority |
| [Traefik](configs/traefik/) | Reverse proxy and TLS routing |

### Observability and MQTT

| Service | Purpose |
| --- | --- |
| [Gatus](ch-vps01/gatus/config.yml.tftpl) | Availability checks from a separate VPS |
| [Grafana](configs/containers/systemd/grafana.container.tftpl) | Dashboards for metrics, logs and traces |
| [Grafana Alloy](configs/alloy/) | Collects and forwards metrics, logs and traces |
| [Prometheus Podman Exporter](configs/containers/systemd/prometheus-podman-exporter.container.tftpl) | Prometheus metrics for Podman |
| [Prusa Exporter](configs/containers/systemd/prusa-exporter.container.tftpl) | Prometheus metrics for Prusa 3D printers |
| [RMQTT](configs/containers/systemd/rmqtt.container.tftpl) | MQTT message broker |
| [Telegraf](configs/telegraf/) | Collects metrics from MQTT |
| [VictoriaMetrics, VictoriaLogs and VictoriaTraces](configs/containers/systemd/victoria/) | Telemetry storage with vmauth for access control |

## Setup

1. Prepare Proxmox API and SSH access, [host storage](docs/storage.md), DNS,
   CA trust and the required Bitwarden, Cloudflare, OIDC and backup accounts.
2. Copy [terraform.tfvars.example](terraform.tfvars.example) to `terraform.tfvars`,
   set the values and run `chmod 600 terraform.tfvars`.
3. Load the Proxmox SSH key into the agent and use the OpenTofu version required
   by [main.tf](main.tf). Set separate keys for `core`, `homelab` and system Quadlets.
   Restrict the root deployment key to the source address seen by sshd after NAT.
   The system provider verifies `system_ssh_host` against `~/.ssh/known_hosts`.
   The rootless provider skips host-key verification.

```sh
tofu init
tofu validate
tofu plan
tofu apply
```

## Fedora CoreOS replacement

Changes to the Ignition snippet replace the VM and its OS disk. The new VM
reattaches the external data zvol and VirtIO-FS shares and redeploys applications.
Keep the OpenTofu state and review the plan while the current VM is reachable.
Use the following command to plan a manual replacement.

```sh
tofu plan -replace=proxmox_virtual_environment_vm.fcos
```

Apply with the same `-replace` argument after reviewing the plan.
Verify the new SSH host key through the Proxmox console before trusting it for
system deployments.

## Application changes

Add files under `configs` and register them with their systemd units in
`applications` in [deployment.tf](deployment.tf), then review and apply.
The user provider deploys over SSH to `homelab`'s `~/.config` and strips
the `.tftpl` suffix. Changes to the
[shared container defaults](configs/containers/systemd/container.d/10-restart.conf)
activate every application with containers. Check application readiness after applying.

The separate `quadlet_deployment.falco` in [fcos.tf](fcos.tf) uses the system
provider. Its SELinux domain `spc_t` permits BPF access. Falco looks up
rootless Podman metadata through the restricted socket proxy. If Falco
cannot start, check `socket-proxy.service` under `homelab` first.

Falcosidekick UI, the Traefik dashboard and Grafana Alloy require both
`oauth2_proxy_access` and `homelab_admins` in Pocket ID. If an old session
lacks group claims, visit `/oauth2/start` on the affected host and grant the
Groups scope. Gatus can only read Traefik's version and Alloy's health there.

Point `falco.<domain>` at Traefik to search seven days of events in Falcosidekick UI.
For older events, query `{source_name="falco"}` in VictoriaLogs. Both stores
can contain command arguments and file paths. Treat their contents as sensitive.

Falco sends events directly to Falcosidekick on host loopback. Alloy scrapes
Falco on port 8765 through `host.containers.internal`. Keep this port closed
to inbound traffic in the FCOS firewall. To check the agent on FCOS, run

```sh
curl -fsS http://127.0.0.1:8765/healthz
curl -fsS http://127.0.0.1:8765/metrics
```

## Secrets and updates

To redeploy a rotated Podman, Gatus or ACME secret, bump its `revision` in
`secret_config.podman`, `secret_config.gatus` or
`secret_config.proxmox_acme_cloudflare_token` and apply. List shared Podman
secrets in every consumer's `secrets` field.

For authenticated ATCR image pulls, store a Podman `auth.json` containing
only the `atcr.io` entry in Bitwarden and set `secret_config.podman.atcr-registry-auth`.
Generate the JSON with `podman login --authfile /path/to/private/auth.json atcr.io` using
an ATCR device credential or an ATProto app password.

[Renovate](renovate.json) proposes image and provider updates.
