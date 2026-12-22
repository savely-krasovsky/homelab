# (Not So) Experimental Homelab

OpenTofu configuration for a Fedora CoreOS VM on Proxmox VE and its rootless Podman services.

[Architecture](#architecture) · [Services](#services) · [Guides](#guides)

## Highlights

- **Replaceable Fedora CoreOS VM** with a persistent ZFS data zvol and four VirtIO-FS shares
- **Per-application [Quadlet deployments][Quadlet provider]** with explicit systemd units and secret dependencies
- **Podman secrets outside OpenTofu state** via ephemeral Bitwarden reads and write-only arguments
- **Passkey-based SSO** through Pocket ID, directly over OIDC or via OAuth2 Proxy
- **YubiKey-backed PKI** with step-ca and internal ACME for Proxmox VE, MikroTik, Prusa Connect Local and IoT
- **Restricted Podman API access** through a [socket proxy] with an allowlist of read-only endpoints
- **CrowdSec AppSec** filtering on Traefik HTTPS routes and **eBPF runtime monitoring** with Falco
- **Intel Arc Pro B50 passthrough** for video transcoding, photo analysis and local text embeddings
- **Daily off-site backups** of the data disk and selected files to both Backblaze B2 and Storj
- **External access checks** from a VPS using authenticated and anonymous probes on the same routes

## Architecture

```mermaid
flowchart LR
    subgraph home["Home server"]
        pve("Proxmox VE<br/>ZFS storage")
        apps("Application VM<br/>Fedora CoreOS")
        pbs("Backup VM<br/>Proxmox Backup Server")
        pve -->|Disk and shares| apps
        pve -->|Backup jobs| pbs
    end

    subgraph offsite["Off site"]
        gatus("Gatus<br/>Monitoring VPS")
        stores("Backblaze B2<br/>Storj")
    end

    apps ---|Probes| gatus
    pbs -->|S3| stores

    classDef local fill:#def5ef,stroke:#479787,color:#124c43
    classDef external fill:#eaf2fb,stroke:#7199cb,color:#17385f
    class pve,apps,pbs local
    class gatus,stores external
    style home fill:none,stroke:#94a3b8
    style offsite fill:none,stroke:#94a3b8
```

OpenTofu provisions the [application VM](fcos.tf) from [Butane](butane/) and
deploys [Quadlets](deployment.tf) over SSH. Traefik, the observability stack
and the other applications run as `homelab`. Falco runs as a system Quadlet.

The backup VM is managed separately. OpenTofu schedules [Proxmox backup jobs](backups.tf)
for the data disk. A [hook](pve/file-backup.sh.tftpl) archives selected files
from snapshots of the `personal` and `observability` datasets.

## Services

| Daily use | Applications |
| --- | --- |
| Photos and files | [Immich] · [OpenCloud] with Collabora · [Static Web Server] for Immich map tiles |
| Reading | [Miniflux] feeds · [Karakeep] bookmarks · [Nogon] semantic search over browsing history |
| Personal tools | [Glance] start page · [SilverBullet] notes · [Outline] wiki · [Actual Budget] |
| Media | [Plex] streaming · [Stash] catalog · [Gopeed] and [qBittorrent] downloads |
| Matrix | [Synapse and MAS] · [Element Web] · [Element Admin] · [Element Call] · [MatrixRTC] |
| Mail and bots | [DavMail] for Exchange · [Masked Email Bot] · [Forward Info Bot] |
| Publishing | [Blog] · [Remark42] comments · [GoatCounter] analytics · [IPFS mirror] |
| AT Protocol | [Tranquil PDS] for personal data · [Tangled Knot] for Git hosting |
| Dev tools and AI | [Opengist] snippets · [Open WebUI] with [Open Terminal] · Read-only [MCP Telegram] via [agentgateway] |

| Infrastructure | Services |
| --- | --- |
| Identity and TLS | [Pocket ID] · [OAuth2 Proxy] · [step-ca] for private certificates |
| Networking | [Traefik] reverse proxy · [Remnawave] proxy management · [SOCKS5 proxy] |
| Security | [nftables] host firewall · [CrowdSec] · [Falco] · [Falcosidekick] alerts via Telegram |
| Telemetry | [Grafana Alloy] → [VictoriaMetrics, VictoriaLogs and VictoriaTraces] |
| Monitoring | [Grafana] [dashboards](dashboards/) and [alerts](grafana.tf) · [Podman Exporter] · [Gatus] on a VPS |
| Home devices | [RMQTT] and [Telegraf] for Shelly power readings · [Prusa Connect Local] and [Prusa Exporter] for 3D printers |

## Guides

[Deployment and updates](docs/deployment.md) · [Storage and backups](docs/storage.md) · [External monitoring](docs/gatus.md) · [IPFS blog mirror](docs/ipfs.md)

[Quadlet provider]: https://github.com/savely-krasovsky/terraform-provider-quadlet
[Actual Budget]: configs/containers/systemd/actual-budget.container.tftpl
[agentgateway]: configs/agentgateway/
[Blog]: configs/sws/blog.toml.tftpl
[CrowdSec]: configs/containers/systemd/crowdsec/
[DavMail]: configs/containers/systemd/davmail/
[Element Admin]: configs/containers/systemd/element-admin.container.tftpl
[Element Call]: configs/containers/systemd/element-call.container.tftpl
[Element Web]: configs/containers/systemd/element-web.container.tftpl
[Falco]: configs/containers/systemd/falco.container
[Falcosidekick]: configs/containers/systemd/falcosidekick/
[Forward Info Bot]: configs/containers/systemd/forward-info-bot.container.tftpl
[Gatus]: ch-vps01/gatus/config.yml.tftpl
[Glance]: configs/glance/
[GoatCounter]: configs/containers/systemd/goatcounter/
[Gopeed]: configs/containers/systemd/gopeed.container.tftpl
[Grafana]: configs/containers/systemd/grafana.container.tftpl
[Grafana Alloy]: configs/alloy/
[Immich]: configs/containers/systemd/immich/
[IPFS mirror]: configs/containers/systemd/ipfs/
[Karakeep]: configs/containers/systemd/karakeep/
[Masked Email Bot]: configs/containers/systemd/masked-email-bot.container.tftpl
[MatrixRTC]: configs/containers/systemd/matrix-rtc/
[MCP Telegram]: configs/containers/systemd/mcp-telegram/
[Miniflux]: configs/containers/systemd/miniflux/
[nftables]: butane/nftables.nft.tftpl
[Nogon]: configs/containers/systemd/nogon/
[OAuth2 Proxy]: configs/containers/systemd/oauth2-proxy/
[Open Terminal]: docs/deployment.md#open-terminal
[Open WebUI]: configs/containers/systemd/open-webui/
[OpenCloud]: configs/containers/systemd/opencloud/
[Opengist]: configs/containers/systemd/opengist.container.tftpl
[Outline]: configs/containers/systemd/outline/
[Plex]: configs/containers/systemd/plex.container.tftpl
[Pocket ID]: configs/containers/systemd/pocket-id.container.tftpl
[Podman Exporter]: configs/containers/systemd/prometheus-podman-exporter.container.tftpl
[Prusa Connect Local]: configs/containers/systemd/prusa-connect.container.tftpl
[Prusa Exporter]: configs/containers/systemd/prusa-exporter.container.tftpl
[qBittorrent]: configs/containers/systemd/qbittorrent.container.tftpl
[Remark42]: configs/containers/systemd/remark42.container.tftpl
[Remnawave]: configs/containers/systemd/remnawave/
[RMQTT]: configs/containers/systemd/rmqtt.container.tftpl
[SilverBullet]: configs/containers/systemd/silverbullet.container.tftpl
[socket proxy]: configs/containers/systemd/socket-proxy.container
[SOCKS5 proxy]: configs/containers/systemd/socks5.container.tftpl
[Stash]: configs/containers/systemd/stash.container.tftpl
[Static Web Server]: configs/containers/systemd/blog.container.tftpl
[step-ca]: configs/containers/systemd/step-ca.container.tftpl
[Synapse and MAS]: configs/containers/systemd/matrix/
[Tangled Knot]: configs/containers/systemd/tangled.container.tftpl
[Telegraf]: configs/telegraf/
[Traefik]: configs/traefik/
[Tranquil PDS]: configs/containers/systemd/tranquil-pds/
[VictoriaMetrics, VictoriaLogs and VictoriaTraces]: configs/containers/systemd/victoria/
