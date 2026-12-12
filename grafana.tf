resource "grafana_apps_dashboard_dashboard_v2" "homelab_overview" {
  metadata {
    uid = "homelab-overview"
  }

  spec {
    json = file("${path.module}/dashboards/homelab-overview.json")
  }

  options {
    allow_ui_updates = false
  }
}

data "grafana_folder" "infra" {
  title = "Infra"
}

data "grafana_data_source" "prometheus" {
  name = "prometheus"
}

data "grafana_data_source" "victoria_logs" {
  name = "victoriametrics-logs-datasource"
}

locals {
  homelab_alerts = {
    homelab-scrape-target-down = {
      name      = "Scrape target down"
      query     = "up"
      condition = "$A == 0"
      pending   = "5m0s"
      panel_id  = 1
      summary   = "Cannot scrape {{ $labels.instance }} ({{ $labels.job }})"
    }
    homelab-crowdsec-metrics-stale = {
      name      = "CrowdSec metrics stale"
      query     = "max(present_over_time(cs_info[5m])) or vector(0)"
      condition = "$A == 0"
      pending   = null
      panel_id  = null
      summary   = "No CrowdSec metrics in the last 5 minutes"
    }
    homelab-crowdsec-parser-stalled = {
      name      = "CrowdSec Traefik parser stalled"
      query     = <<-PROMQL
        (
          sum(increase(traefik_entrypoint_requests_total{entrypoint=~"websecure|podmanWebsecure"}[10m])) > 0
          and max(present_over_time(cs_info[5m]))
          unless sum(increase(cs_parser_hits_ok_total{acquis_type="traefik"}[10m])) > 0
        ) or vector(0)
      PROMQL
      condition = "$A > 0"
      pending   = null
      panel_id  = null
      summary   = "Traefik received HTTPS requests but CrowdSec parsed none in 10 minutes"
    }
    homelab-crowdsec-appsec-stalled = {
      name      = "CrowdSec AppSec stalled"
      query     = <<-PROMQL
        (
          sum(increase(traefik_entrypoint_requests_total{entrypoint=~"websecure|podmanWebsecure"}[10m])) > 0
          and max(present_over_time(cs_info[5m]))
          unless sum(increase(cs_appsec_reqs_total[10m])) > 0
        ) or vector(0)
      PROMQL
      condition = "$A > 0"
      pending   = null
      panel_id  = null
      summary   = "Traefik received HTTPS requests but CrowdSec AppSec inspected none in 10 minutes"
    }
    homelab-crowdsec-bouncer-stalled = {
      name      = "CrowdSec bouncer sync stalled"
      query     = <<-PROMQL
        (
          max(present_over_time(cs_info[5m]))
          unless sum(increase(cs_lapi_bouncer_requests_total{bouncer=~"traefik(@.*)?",method="GET",route="/v1/decisions/stream"}[5m])) > 0
        ) or vector(0)
      PROMQL
      condition = "$A > 0"
      pending   = null
      panel_id  = null
      summary   = "Traefik has not polled CrowdSec decisions in the last 5 minutes"
    }
    homelab-pocket-id-audit = {
      name           = "Pocket ID security changes"
      datasource_uid = data.grafana_data_source.victoria_logs.uid
      query_options  = { queryType = "stats" }
      no_data_state  = "Ok"
      # Count retries once and keep identities and raw metadata out of notifications.
      query     = <<-LOGSQL
        _time:5m {source_name="pocket-id-audit"} source:="pocket-id" _msg:in(
          "ADMIN_GRANTED", "ADMIN_REVOKED", "PASSKEY_ADDED", "PASSKEY_REMOVED",
          "API_KEY_CREATED", "API_KEY_RENEWED", "API_KEY_REVOKED",
          "CLIENT_CREATED", "CLIENT_UPDATED", "CLIENT_DELETED",
          "CLIENT_SECRET_CREATED", "CLIENT_SECRET_DELETED", "CLIENT_GROUP_ADDED", "CLIENT_GROUP_REMOVED",
          "GROUP_UPDATED", "GROUP_DELETED", "GROUP_MEMBER_ADDED", "GROUP_MEMBER_REMOVED",
          "LOGIN_CODE_CREATED", "TOKEN_SIGN_IN", "EMAIL_CHANGED", "ACCOUNT_DISABLED", "ACCOUNT_DELETED"
        )
        | rename _msg as event
        | stats by (event) count_uniq(id) as events
      LOGSQL
      condition = "$A > 0"
      pending   = null
      panel_id  = null
      summary   = "Pocket ID · {{ $labels.event }} × {{ printf \"%.0f\" $values.A.Value }}"
    }
    homelab-filesystem-space = {
      name      = "Filesystem usage above 85%"
      query     = <<-PROMQL
        100 * (1 - node_filesystem_avail_bytes{mountpoint=~"/var|/var/mnt/(docker|media|observability|personal|random)"} / node_filesystem_size_bytes{mountpoint=~"/var|/var/mnt/(docker|media|observability|personal|random)"})
      PROMQL
      condition = "$A > 85"
      pending   = "15m0s"
      panel_id  = 21
      summary   = "{{ $labels.mountpoint }} is {{ printf \"%.1f\" $values.A.Value }}% full"
    }
    homelab-oom-kill = {
      name      = "FCOS OOM kill"
      query     = "increase(node_vmstat_oom_kill[10m])"
      condition = "$A > 0"
      pending   = null
      panel_id  = 6
      summary   = "FCOS reported an OOM kill in the last 10 minutes"
    }
    homelab-filesystem-unavailable = {
      name      = "FCOS filesystem unavailable"
      query     = <<-PROMQL
        (
          max by (mountpoint) (
            node_filesystem_readonly{instance="host.containers.internal:9100",mountpoint=~"/var/mnt/(docker|observability|personal)"}
          )
          or label_set(vector(2), "mountpoint", "/var/mnt/docker")
          or label_set(vector(2), "mountpoint", "/var/mnt/observability")
          or label_set(vector(2), "mountpoint", "/var/mnt/personal")
        ) and on () (node_scrape_collector_success{instance="host.containers.internal:9100",collector="filesystem"} == 1)
      PROMQL
      condition = "$A > 0"
      pending   = "5m0s"
      panel_id  = 5
      summary   = "{{ $labels.mountpoint }} is {{ if gt $values.A.Value 1.0 }}unmounted{{ else }}read-only{{ end }}"
    }
    homelab-proxmox-metrics-stale = {
      name      = "Proxmox metrics stale"
      query     = <<-PROMQL
        max by (host) (
          present_over_time(memory_memused{host="pve",object="nodes"}[5m])
          or present_over_time(memory_memused{host="pbs",object="host"}[5m])
        )
        or label_set(vector(0), "host", "pve")
        or label_set(vector(0), "host", "pbs")
      PROMQL
      condition = "$A == 0"
      pending   = null
      panel_id  = 15
      summary   = "No metrics from {{ $labels.host }} in the last 5 minutes"
    }
  }
}

resource "grafana_apps_rules_alertrule_v1beta1" "homelab" {
  for_each = local.homelab_alerts

  metadata {
    uid        = each.key
    folder_uid = data.grafana_folder.infra.uid
  }

  spec {
    title          = each.value.name
    for            = each.value.pending
    no_data_state  = try(each.value.no_data_state, "NoData")
    exec_err_state = "Error"

    trigger {
      interval = "1m"
    }

    annotations = {
      summary = each.value.summary
    }

    panel_ref = each.value.panel_id == null ? null : {
      dashboard_uid = grafana_apps_dashboard_dashboard_v2.homelab_overview.metadata.uid
      panel_id      = each.value.panel_id
    }

    notification_settings {
      simplified_routing {
        contact_point = "Telegram"
        group_by      = ["grafana_folder", "alertname"]
      }
    }

    expressions = {
      A = {
        datasource_uid = try(each.value.datasource_uid, data.grafana_data_source.prometheus.uid)
        query_type     = null
        source         = false
        relative_time_range = {
          from = "10m0s"
          to   = "0s"
        }
        model = jsonencode(merge({
          expr          = trimspace(each.value.query)
          refId         = "A"
          intervalMs    = 1000
          maxDataPoints = 43200
        }, try(each.value.query_options, { instant = true, range = false })))
      }
      B = {
        datasource_uid      = null
        query_type          = null
        source              = true
        relative_time_range = null
        model = jsonencode({
          expression    = each.value.condition
          refId         = "B"
          type          = "math"
          intervalMs    = 1000
          maxDataPoints = 43200
        })
      }
    }
  }
}
