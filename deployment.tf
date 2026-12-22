# One application owns its configuration, supporting Quadlets and activation policy.
# Paths name files or directories inside configs, including addressed drop-ins.
# Secret names are explicit; shared secrets appear in each consumer.
locals {
  networks = {
    falcosidekick-network = ["containers/systemd/networks/falcosidekick.network"]
    mcp-telegram-network  = ["containers/systemd/networks/mcp-telegram.network"]
    reverse-proxy         = ["containers/systemd/networks/reverse-proxy.network"]
  }

  applications = {
    actual-budget = {
      paths   = ["containers/systemd/actual-budget.container"]
      restart = ["actual-budget.service"]
      secrets = ["actual-openid-client-secret"]
    }

    agentgateway = {
      paths   = ["containers/systemd/agentgateway.container", "agentgateway"]
      restart = ["agentgateway.service"]
      secrets = ["agentgateway-session-key"]
    }

    blog = {
      paths   = ["containers/systemd/blog.container", "sws/blog.toml", "sws/immich", "blog"]
      restart = ["blog.service"]
      secrets = ["immich-map-key"]
    }

    crowdsec = {
      paths   = ["containers/systemd/crowdsec", "crowdsec"]
      restart = ["crowdsec-pod.service"]
      secrets = ["crowdsec-auth-oidc-client-secret", "crowdsec-lapi-password"]
    }

    crowdsec-hub-update = {
      paths = [
        "crowdsec-hub/update.sh",
        "systemd/user/crowdsec-hub-update.service",
        "systemd/user/crowdsec-hub-update.timer",
      ]
      restart = ["crowdsec-hub-update.timer"]
      enable  = ["crowdsec-hub-update.timer"]
    }

    davmail = {
      paths   = ["containers/systemd/davmail"]
      restart = ["davmail.service", "davmail-config-volume.service"]
    }

    element-admin = {
      paths   = ["containers/systemd/element-admin.container"]
      restart = ["element-admin.service"]
    }

    element-call = {
      paths   = ["containers/systemd/element-call.container", "element/call.json"]
      restart = ["element-call.service"]
    }

    element-web = {
      paths   = ["containers/systemd/element-web.container", "element/web.json"]
      restart = ["element-web.service"]
    }

    falcosidekick = {
      paths   = ["containers/systemd/falcosidekick"]
      restart = ["falcosidekick-pod.service"]
      secrets = ["falco-telegram-token"]
    }

    forward-info-bot = {
      paths   = ["containers/systemd/forward-info-bot.container"]
      restart = ["forward-info-bot.service"]
      secrets = ["forward-info-bot-telegram-token"]
    }

    glance = {
      paths   = ["containers/systemd/glance.container", "glance"]
      restart = ["glance.service"]
      secrets = ["glance-github-token"]
    }

    goatcounter = {
      paths   = ["containers/systemd/goatcounter"]
      restart = ["goatcounter-pod.service"]
      secrets = ["goatcounter-postgres-password"]
    }

    gopeed = {
      paths   = ["containers/systemd/gopeed.container"]
      restart = ["gopeed.service"]
    }

    grafana = {
      paths   = ["containers/systemd/grafana.container", "grafana"]
      restart = ["grafana.service"]
      secrets = ["grafana-oauth2-client-secret", "vmauth-grafana-bearer-token"]
    }

    grafana-alloy = {
      paths   = ["containers/systemd/grafana-alloy.container", "alloy"]
      restart = ["grafana-alloy.service"]
      secrets = [
        "immich-postgres-password",
        "mas-postgres-password",
        "meili-master-key",
        "miniflux-postgres-password",
        "opencloud-collabora-password",
        "outline-postgres-password",
        "remnawave-metrics-pass",
        "remnawave-postgres-password",
        "synapse-postgres-password",
        "vmauth-alloy-bearer-token",
      ]
    }

    immich = {
      paths   = ["containers/systemd/immich"]
      restart = ["immich-pod.service"]
      secrets = ["immich-postgres-password"]
    }

    ipfs = {
      paths = [
        "containers/systemd/ipfs",
        "ipfs",
        "systemd/user/ipfs-publish-blog.service",
      ]
      restart = ["ipfs-pod.service"]
      secrets = ["ipfs-blog-ipns-private-key"]
    }

    karakeep = {
      paths   = ["containers/systemd/karakeep"]
      restart = ["karakeep-pod.service"]
      secrets = [
        "karakeep-oauth-client-secret",
        "karakeep-openai-api-key",
        "meili-master-key",
        "nextauth-secret",
      ]
    }

    masked-email-bot = {
      paths   = ["containers/systemd/masked-email-bot.container"]
      restart = ["masked-email-bot.service"]
      secrets = ["masked-email-bot-telegram-token"]
    }

    matrix = {
      paths   = ["containers/systemd/matrix", "matrix"]
      restart = ["matrix-pod.service"]
      secrets = [
        "coturn-turn-shared-secret",
        "mas-oidc-client-secret",
        "mas-postgres-password",
        "mas-secret",
        "mas-secrets-encryption",
        "mas-secrets-p256-key",
        "mas-secrets-p384-key",
        "mas-secrets-rsa-key",
        "mas-secrets-secp256k1-key",
        "mas-smtp-password",
        "matrix-rtc-jwt-registration",
        "synapse-form-secret",
        "synapse-macaroon-secret-key",
        "synapse-postgres-password",
        "synapse-registration-shared-secret",
      ]
    }

    matrix-rtc = {
      paths   = ["containers/systemd/matrix-rtc", "matrix-rtc"]
      restart = ["matrix-rtc-pod.service"]
      secrets = [
        "matrix-rtc-jwt-registration",
        "matrix-rtc-livekit-key",
        "matrix-rtc-livekit-keys",
        "matrix-rtc-livekit-secret",
      ]
    }

    mcp-telegram = {
      paths   = ["containers/systemd/mcp-telegram"]
      restart = ["mcp-telegram.service"]
      secrets = ["mcp-telegram-2fa-password", "mcp-telegram-api-hash"]
    }

    miniflux = {
      paths   = ["containers/systemd/miniflux"]
      restart = ["miniflux-pod.service"]
      secrets = [
        "miniflux-database-url",
        "miniflux-oauth2-client-secret",
        "miniflux-postgres-password",
      ]
    }

    nogon = {
      paths   = ["containers/systemd/nogon"]
      restart = ["nogon-pod.service"]
      secrets = ["nogon-oidc-client-secret"]
    }

    oauth2-proxy = {
      paths   = ["containers/systemd/oauth2-proxy"]
      restart = ["oauth2-proxy-pod.service"]
      secrets = ["oauth2-proxy-client-secret", "oauth2-proxy-cookie-secret"]
    }

    open-webui = {
      paths   = ["containers/systemd/open-webui"]
      restart = ["open-terminal.service", "open-webui-pod.service"]
      secrets = [
        "open-terminal-api-key",
        "open-webui-oauth-client-secret",
        "open-webui-pocket-id-client-secret",
        "open-webui-secret-key",
      ]
    }

    opencloud = {
      paths = [
        "containers/systemd/opencloud",
        "opencloud",
        "systemd/user/opencloud.target",
      ]
      restart = ["opencloud.target"]
      enable  = ["opencloud.target"]
      secrets = [
        "opencloud-collabora-password",
        "opencloud-collabora-proof-key",
        "opencloud-smtp-password",
      ]
    }

    opengist = {
      paths   = ["containers/systemd/opengist.container"]
      restart = ["opengist.service"]
      secrets = ["opengist-oidc-secret"]
    }

    outline = {
      paths   = ["containers/systemd/outline"]
      restart = ["outline-pod.service"]
      secrets = [
        "outline-database-url",
        "outline-oidc-client-secret",
        "outline-postgres-password",
        "outline-secret-key",
        "outline-smtp-password",
        "outline-utils-secret",
      ]
    }

    plex = {
      paths   = ["containers/systemd/plex.container"]
      restart = ["plex.service"]
    }

    pocket-id = {
      paths   = ["containers/systemd/pocket-id.container"]
      restart = ["pocket-id.service"]
      secrets = ["pocket-id-encryption-key", "pocket-id-maxmind-license-key", "vmauth-pocket-id-audit-token"]
    }

    podman = {
      paths   = ["containers/containers.conf.d/10-healthcheck-events.conf"]
      restart = []
    }

    prometheus-podman-exporter = {
      paths   = ["containers/systemd/prometheus-podman-exporter.container"]
      restart = ["prometheus-podman-exporter.service"]
    }

    prusa-connect = {
      paths = [
        "containers/systemd/prusa-connect.container",
        "containers/systemd/prusa-connect-acme.container",
        "systemd/user/prusa-connect-acme.timer",
        "prusa-connect",
      ]
      restart = ["prusa-connect.service", "prusa-connect-acme.timer"]
      enable  = ["prusa-connect-acme.timer"]
    }

    prusa-exporter = {
      paths   = ["containers/systemd/prusa-exporter.container", "prusa-exporter"]
      restart = ["prusa-exporter.service"]
    }

    qbittorrent = {
      paths   = ["containers/systemd/qbittorrent.container"]
      restart = ["qbittorrent.service"]
    }

    remark42 = {
      paths   = ["containers/systemd/remark42.container"]
      restart = ["remark42.service"]
      secrets = [
        "remark42-secret",
        "remark42-auth-google-csec",
        "remark42-auth-github-csec",
        "remark42-auth-yandex-csec",
        "remark42-auth-microsoft-csec",
        "remark42-telegram-token",
        "remark42-smtp-password",
      ]
    }

    remnawave = {
      paths   = ["containers/systemd/remnawave"]
      restart = ["remnawave-pod.service"]
      secrets = [
        "remnawave-api-token",
        "remnawave-database-url",
        "remnawave-jwt-auth-secret",
        "remnawave-metrics-pass",
        "remnawave-postgres-password",
      ]
    }

    rmqtt = {
      paths   = ["containers/systemd/rmqtt.container"]
      restart = ["rmqtt.service"]
    }

    silverbullet = {
      paths   = ["containers/systemd/silverbullet.container"]
      restart = ["silverbullet.service"]
    }

    socks5 = {
      paths   = ["containers/systemd/socks5.container", "socks5/3proxy.cfg"]
      restart = ["socks5.service"]
      secrets = ["socks5-users"]
    }

    stash = {
      paths   = ["containers/systemd/stash.container"]
      restart = ["stash.service"]
    }

    step-ca = {
      paths   = ["containers/systemd/step-ca.container", "step-ca"]
      restart = ["step-ca.service"]
      secrets = ["step-ca-yubikey-pin"]
    }

    tangled = {
      paths   = ["containers/systemd/tangled.container"]
      restart = ["tangled.service"]
      secrets = ["atcr-registry-auth", "knot-master-key"]
    }

    telegraf = {
      paths   = ["containers/systemd/telegraf.container", "telegraf"]
      restart = ["telegraf.service"]
    }

    traefik = {
      paths = [
        "containers/systemd/traefik.container",
        "traefik",
        "systemd/user/http.socket",
        "systemd/user/https.socket",
        "systemd/user/imaps.socket",
        "systemd/user/ldaps.socket",
        "systemd/user/smtps.socket",
      ]
      restart = [
        "http.socket",
        "https.socket",
        "imaps.socket",
        "ldaps.socket",
        "smtps.socket",
      ]
      try_restart = ["traefik.service"]
      enable = [
        "http.socket",
        "https.socket",
        "imaps.socket",
        "ldaps.socket",
        "smtps.socket",
      ]
      secrets = [
        "immich-map-key",
        "remnawave-xhttp-path",
        "traefik-cf-dns-api-token",
        "traefik-crowdsec-lapi-key",
      ]
    }

    traefik-logrotate = {
      paths = [
        "logrotate/traefik.conf",
        "systemd/user/traefik-logrotate.service",
        "systemd/user/traefik-logrotate.timer",
      ]
      restart = ["traefik-logrotate.timer"]
      enable  = ["traefik-logrotate.timer"]
    }

    tranquil-pds = {
      paths   = ["containers/systemd/tranquil-pds"]
      restart = ["tranquil-pds-pod.service"]
      secrets = [
        "atcr-registry-auth",
        "tranquil-pds-database-url",
        "tranquil-pds-dpop-secret",
        "tranquil-pds-jwt-secret",
        "tranquil-pds-master-key",
        "tranquil-pds-oauth2-client-secret",
        "tranquil-pds-postgres-password",
        "tranquil-pds-smtp-password",
      ]
    }

    victoria = {
      paths   = ["containers/systemd/victoria", "vmauth"]
      restart = ["victoria-pod.service"]
      secrets = [
        "vmauth-alloy-bearer-token",
        "vmauth-fedora-coreos-bearer-token",
        "vmauth-grafana-bearer-token",
        "vmauth-logs-oidc-client-secret",
        "vmauth-oidc-client-secret",
        "vmauth-pbs-bearer-token",
        "vmauth-pocket-id-audit-token",
        "vmauth-pve-bearer-token",
        "vmauth-sso-cookie-secret",
        "vmauth-traces-oidc-client-secret",
      ]
    }

  }

  config_files = {
    for cfgpath in fileset("${path.module}/configs", "**") :
    trimsuffix(cfgpath, ".tftpl") => templatefile("${path.module}/configs/${cfgpath}", local.template_config)
  }

  deployment_paths = merge(
    { for name, app in local.applications : name => app.paths },
    local.networks,
    { socket-proxy = ["containers/systemd/socket-proxy.container"] },
  )

  deployment_sources = {
    for name, paths in local.deployment_paths : name => {
      for path, content in local.config_files : path => content
      if anytrue([
        for owned in paths : path == owned || startswith(path, "${owned}/") || startswith(path, "${owned}.d/")
      ])
    }
  }

  # The common drop-in is a source only; each container gets an owned copy.
  deployment_files = {
    for name, files in local.deployment_sources : name => merge(
      files,
      {
        for path in keys(files) :
        "${path}.d/10-restart.conf" => local.config_files["containers/systemd/container.d/10-restart.conf"]
        if startswith(path, "containers/systemd/") && endswith(path, ".container")
      },
    )
  }
}
