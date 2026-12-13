resource "pocketid_application_config" "main" {
  session_duration       = "10080" # 7 days in minutes
  allow_user_signups     = "withToken"
  allow_own_account_edit = "true"
  require_user_email     = "true"
  email_verification     = "optional"
  emails_verified        = "true"

  signup_default_user_group_ids = "[]"
  signup_default_custom_claims  = "[]"
}

resource "pocketid_group" "homelab_admins" {
  name          = "homelab_admins"
  friendly_name = "Homelab Admins"

  custom_claims = {
    grafana_role    = "GrafanaAdmin"
    immich_role     = "admin"
    opencloud_role  = "opencloudAdmin"
    remnawaveAccess = "true"
  }
}

resource "pocketid_group" "homelab_users" {
  name          = "homelab_users"
  friendly_name = "Homelab Users"

  custom_claims = {
    immich_quota   = "100"
    immich_role    = "user"
    opencloud_role = "opencloudUser"
  }
}

resource "pocketid_group" "oauth2_proxy_access" {
  name          = "oauth2_proxy_access"
  friendly_name = "OAuth2 Proxy Access"
}

resource "pocketid_group" "tailscale_access" {
  name          = "tailscale_access"
  friendly_name = "Tailscale Access"
}

locals {
  mas_upstream_id = "01K7WMWMAB8M7J0HR3S5FM5DR2"

  selfhst_icons   = "https://raw.githubusercontent.com/selfhst/icons/main/svg"
  dashboard_icons = "https://raw.githubusercontent.com/homarr-labs/dashboard-icons/main/svg"

  admin_groups   = [pocketid_group.homelab_admins.id]
  homelab_groups = concat(local.admin_groups, [pocketid_group.homelab_users.id])

  oauth2_proxy_hosts = [
    for host in ["alloy.grafana", "falco", "glance", "gopeed", "qb", "stash", "traefik"] :
    "${host}.${var.site_config.base_domain}"
  ]

  oidc_config = {
    actual_budget_client_id    = pocketid_client.actual_budget.id
    crowdsec_client_id         = pocketid_client.crowdsec.id
    gatus_client_id            = pocketid_client.gatus.id
    grafana_client_id          = pocketid_client.grafana.id
    homelab_admin_group        = pocketid_group.homelab_admins.name
    homelab_user_group         = pocketid_group.homelab_users.name
    karakeep_client_id         = pocketid_client.karakeep.id
    mas_upstream_id            = local.mas_upstream_id
    matrix_client_id           = pocketid_client.matrix.id
    miniflux_client_id         = pocketid_client.miniflux.id
    miniflux_redirect_url      = one(pocketid_client.miniflux.callback_urls)
    nogon_client_id            = pocketid_client.nogon.id
    oauth2_proxy_client_id     = pocketid_client.oauth2_proxy.id
    oauth2_proxy_hosts         = local.oauth2_proxy_hosts
    open_webui_client_id       = pocketid_client.open_webui.id
    opencloud_client_id        = pocketid_client.opencloud.id
    opengist_client_id         = pocketid_client.opengist.id
    outline_client_id          = pocketid_client.outline.id
    prusa_connect_client_id    = pocketid_client.prusa_connect.id
    tranquil_pds_client_id     = pocketid_client.tranquil_pds.id
    victoria_logs_client_id    = pocketid_client.victoria_logs.id
    victoria_metrics_client_id = pocketid_client.victoria_metrics.id
    victoria_traces_client_id  = pocketid_client.victoria_traces.id
  }
}

resource "pocketid_client" "actual_budget" {
  name                = "Actual Budget"
  launch_url          = "https://actual.${var.site_config.base_domain}"
  callback_urls       = ["https://actual.${var.site_config.base_domain}/openid/callback"]
  allowed_user_groups = local.homelab_groups
  logo_url            = "${local.selfhst_icons}/actual-budget.svg"
  dark_logo_url       = "${local.selfhst_icons}/actual-budget-light.svg"
}

resource "pocketid_client" "crowdsec" {
  name                = "Crowdsec"
  launch_url          = "https://crowdsec.${var.site_config.base_domain}"
  callback_urls       = ["https://crowdsec.${var.site_config.base_domain}/api/auth/oidc/callback"]
  allowed_user_groups = local.homelab_groups
  logo_url            = "${local.selfhst_icons}/crowdsec.svg"
  dark_logo_url       = "${local.selfhst_icons}/crowdsec-light.svg"
}

resource "pocketid_client" "gatus" {
  name                = "Gatus"
  launch_url          = "https://status.${var.site_config.base_domain}"
  callback_urls       = []
  pkce_enabled        = false
  allowed_user_groups = local.admin_groups
  logo_url            = "${local.selfhst_icons}/gatus.svg"
  dark_logo_url       = "${local.selfhst_icons}/gatus-light.svg"
}

resource "pocketid_client" "grafana" {
  name                = "Grafana"
  launch_url          = "https://grafana.${var.site_config.base_domain}"
  callback_urls       = ["https://grafana.${var.site_config.base_domain}/login/generic_oauth"]
  allowed_user_groups = local.admin_groups
  logo_url            = "${local.selfhst_icons}/grafana.svg"
  dark_logo_url       = "${local.selfhst_icons}/grafana-light.svg"
}

resource "pocketid_client" "immich" {
  name       = "Immich"
  launch_url = "https://immich.${var.site_config.base_domain}"
  callback_urls = [
    "app.immich:///oauth-callback",
    "https://immich.${var.site_config.base_domain}/auth/login",
    "https://immich.${var.site_config.base_domain}/user-settings",
    "http://localhost:3000/auth/login",
  ]
  is_public           = true
  allowed_user_groups = local.homelab_groups
  logo_url            = "${local.selfhst_icons}/immich.svg"
  dark_logo_url       = "${local.selfhst_icons}/immich-light.svg"
}

resource "pocketid_client" "karakeep" {
  name                = "Karakeep"
  launch_url          = "https://karakeep.${var.site_config.base_domain}"
  callback_urls       = ["https://karakeep.${var.site_config.base_domain}/api/auth/callback/custom"]
  allowed_user_groups = local.homelab_groups
  logo_url            = "${local.selfhst_icons}/karakeep.svg"
  dark_logo_url       = "${local.selfhst_icons}/karakeep-light.svg"
}

resource "pocketid_client" "matrix" {
  name                = "Matrix Account"
  launch_url          = "https://matrix-account.${var.site_config.base_domain}"
  callback_urls       = ["https://matrix-account.${var.site_config.base_domain}/upstream/callback/${local.mas_upstream_id}"]
  allowed_user_groups = [] # All Pocket ID accounts, including users without groups.
  logo_url            = "${local.selfhst_icons}/matrix.svg"
  dark_logo_url       = "${local.selfhst_icons}/matrix-light.svg"
}

resource "pocketid_client" "miniflux" {
  name                = "Miniflux"
  launch_url          = "https://miniflux.${var.site_config.base_domain}"
  callback_urls       = ["https://miniflux.${var.site_config.base_domain}/oauth2/oidc/callback"]
  allowed_user_groups = local.homelab_groups
  logo_url            = "${local.selfhst_icons}/miniflux.svg"
  dark_logo_url       = "${local.selfhst_icons}/miniflux-light.svg"
}

resource "pocketid_client" "nogon" {
  name                = "Nogon"
  launch_url          = "https://nogon.${var.site_config.base_domain}"
  callback_urls       = ["https://nogon.${var.site_config.base_domain}/api/oauth/callback?provider=oidc"]
  allowed_user_groups = local.homelab_groups
  logo_url            = "${local.selfhst_icons}/nogon.svg"
  dark_logo_url       = "${local.selfhst_icons}/nogon-light.svg"
}

resource "pocketid_client" "oauth2_proxy" {
  name                = "OAuth2 Proxy"
  callback_urls       = formatlist("https://%s/oauth2/callback", local.oauth2_proxy_hosts)
  allowed_user_groups = [pocketid_group.oauth2_proxy_access.id]
  logo_url            = "${local.selfhst_icons}/oauth2-proxy.svg"
  dark_logo_url       = "${local.selfhst_icons}/oauth2-proxy-light.svg"
}

resource "pocketid_client" "open_webui" {
  name                = "Open WebUI"
  launch_url          = "https://ai.${var.site_config.base_domain}"
  callback_urls       = ["https://ai.${var.site_config.base_domain}/oauth/oidc/callback"]
  allowed_user_groups = local.homelab_groups
  logo_url            = "${local.dashboard_icons}/open-webui.svg"
  dark_logo_url       = "${local.dashboard_icons}/open-webui-light.svg"
}

resource "pocketid_client" "opencloud" {
  name       = "OpenCloud"
  launch_url = "https://cloud.${var.site_config.base_domain}/"
  callback_urls = [
    "https://cloud.${var.site_config.base_domain}/",
    "https://cloud.${var.site_config.base_domain}/oidc-callback.html",
    "https://cloud.${var.site_config.base_domain}/oidc-silent-redirect.html",
    "oc://android.opencloud.eu",
    "oc://ios.opencloud.eu",
    "http://127.0.0.1",
  ]
  logout_callback_urls = ["oc://android.opencloud.eu"]
  is_public            = true
  allowed_user_groups  = local.homelab_groups
  logo_url             = "${local.selfhst_icons}/opencloud.svg"
  dark_logo_url        = "${local.selfhst_icons}/opencloud-light.svg"
}

resource "pocketid_client" "opengist" {
  name                = "Opengist"
  launch_url          = "https://gist.${var.site_config.base_domain}"
  callback_urls       = ["https://gist.${var.site_config.base_domain}/oauth/openid-connect/callback"]
  allowed_user_groups = local.homelab_groups
  logo_url            = "${local.selfhst_icons}/opengist.svg"
  dark_logo_url       = "${local.selfhst_icons}/opengist-light.svg"
}

resource "pocketid_client" "outline" {
  name                = "Outline"
  launch_url          = "https://outline.${var.site_config.base_domain}"
  callback_urls       = ["https://outline.${var.site_config.base_domain}/auth/oidc.callback"]
  allowed_user_groups = local.homelab_groups
  logo_url            = "${local.selfhst_icons}/outline.svg"
  dark_logo_url       = "${local.selfhst_icons}/outline-light.svg"
}

resource "pocketid_client" "proxmox" {
  name                      = "Proxmox"
  launch_url                = "https://pve.lan.${var.site_config.base_domain}:8006"
  callback_urls             = ["https://pve.lan.${var.site_config.base_domain}:8006"]
  requires_reauthentication = true
  allowed_user_groups       = local.admin_groups
  logo_url                  = "${local.selfhst_icons}/proxmox.svg"
  dark_logo_url             = "${local.selfhst_icons}/proxmox-light.svg"
}

resource "pocketid_client" "prusa_connect" {
  name                = "Prusa Connect Local"
  launch_url          = "https://prusa.${var.site_config.base_domain}"
  callback_urls       = ["https://prusa.${var.site_config.base_domain}/api/v1/auth/callback"]
  is_public           = true
  pkce_enabled        = true
  allowed_user_groups = local.admin_groups
}

resource "pocketid_client" "remnawave" {
  name       = "Remnawave"
  launch_url = "https://rw.${var.site_config.base_domain}"
  callback_urls = [
    "https://rw.${var.site_config.base_domain}/oauth2/callback/pocketid",
    "https://rw.${var.site_config.base_domain}/oauth2/callback/generic",
  ]
  allowed_user_groups = local.admin_groups
  logo_url            = "${local.dashboard_icons}/remnawave.svg"
  dark_logo_url       = "${local.dashboard_icons}/remnawave.svg"
}

resource "pocketid_client" "silverbullet" {
  name                = "SilverBullet"
  launch_url          = "https://silverbullet.${var.site_config.base_domain}"
  callback_urls       = ["https://silverbullet.${var.site_config.base_domain}/.auth/central/oidc/callback"]
  allowed_user_groups = local.homelab_groups
  logo_url            = "https://raw.githubusercontent.com/selfhst/icons/main/png/silverbullet.png"
}

resource "pocketid_client" "step_ca" {
  name                      = "Step CA"
  callback_urls             = ["http://127.0.0.1"]
  is_public                 = true
  requires_reauthentication = true
  allowed_user_groups       = local.admin_groups
  logo_url                  = "${local.selfhst_icons}/step-ca.svg"
  dark_logo_url             = "${local.selfhst_icons}/step-ca-light.svg"
}

resource "pocketid_client" "tailscale" {
  name                      = "Tailscale"
  callback_urls             = ["https://login.tailscale.com/a/oauth_response"]
  requires_reauthentication = true
  allowed_user_groups       = [pocketid_group.tailscale_access.id]
  logo_url                  = "${local.selfhst_icons}/tailscale.svg"
  dark_logo_url             = "${local.selfhst_icons}/tailscale-light.svg"
}

resource "pocketid_client" "tranquil_pds" {
  name                = "Tranquil"
  launch_url          = "https://pds.${var.site_config.base_domain}"
  callback_urls       = ["https://pds.${var.site_config.base_domain}/oauth/sso/callback"]
  allowed_user_groups = local.admin_groups
  logo_url            = "${local.selfhst_icons}/bluesky.svg"
  dark_logo_url       = "${local.selfhst_icons}/bluesky-light.svg"
}

resource "pocketid_client" "victoria_logs" {
  name                = "VictoriaLogs"
  launch_url          = "https://logs.${var.site_config.base_domain}"
  callback_urls       = ["https://logs.${var.site_config.base_domain}/_vmauth/sso/callback"]
  pkce_enabled        = false
  allowed_user_groups = local.admin_groups
  logo_url            = "${local.selfhst_icons}/victorialogs.svg"
  dark_logo_url       = "${local.selfhst_icons}/victorialogs-light.svg"
}

resource "pocketid_client" "victoria_metrics" {
  name                = "VictoriaMetrics"
  launch_url          = "https://metrics.${var.site_config.base_domain}"
  callback_urls       = ["https://metrics.${var.site_config.base_domain}/_vmauth/sso/callback"]
  pkce_enabled        = false
  allowed_user_groups = local.admin_groups
  logo_url            = "${local.selfhst_icons}/victoriametrics.svg"
  dark_logo_url       = "${local.selfhst_icons}/victoriametrics-light.svg"
}

resource "pocketid_client" "victoria_traces" {
  name                = "VictoriaTraces"
  launch_url          = "https://traces.${var.site_config.base_domain}"
  callback_urls       = ["https://traces.${var.site_config.base_domain}/_vmauth/sso/callback"]
  pkce_enabled        = false
  allowed_user_groups = local.admin_groups
  logo_url            = "${local.selfhst_icons}/victoriametrics.svg"
  dark_logo_url       = "${local.selfhst_icons}/victoriametrics-light.svg"
}

resource "pocketid_client" "wg_easy" {
  name       = "wg-easy"
  launch_url = "https://ru-vps01.${var.site_config.base_domain}"
  callback_urls = [
    "https://ru-vps01.${var.site_config.base_domain}/api/auth/oidc/callback",
    "https://ru-vps01.${var.site_config.base_domain}/api/auth/oidc/link",
  ]
  allowed_user_groups = local.admin_groups
  logo_url            = "${local.selfhst_icons}/wireguard-transparent.svg"
  dark_logo_url       = "${local.selfhst_icons}/wireguard-transparent-light.svg"
}

# Pocket ID refreshes names and redirects from CIMD. The provider still requires callback_urls.
resource "pocketid_client" "codex" {
  name                = "Codex"
  is_public           = true
  callback_urls       = []
  allowed_user_groups = local.homelab_groups
  logo_url            = "https://raw.githubusercontent.com/lobehub/lobe-icons/master/packages/static-svg/icons/codex-color.svg"
  dark_logo_url       = "https://raw.githubusercontent.com/lobehub/lobe-icons/master/packages/static-svg/icons/codex-color.svg"

  lifecycle {
    ignore_changes = [name, callback_urls, logout_callback_urls]
  }
}

resource "pocketid_client" "chatgpt" {
  name                = "ChatGPT"
  is_public           = true
  callback_urls       = []
  allowed_user_groups = local.homelab_groups
  logo_url            = "${local.selfhst_icons}/chatgpt.svg"
  dark_logo_url       = "${local.selfhst_icons}/chatgpt-light.svg"

  lifecycle {
    ignore_changes = [name, callback_urls, logout_callback_urls]
  }
}
