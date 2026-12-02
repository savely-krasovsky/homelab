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
    homelab-backup-overdue = {
      name      = "PVE backup overdue"
      query     = <<-PROMQL
        (
          max by (backup_job) (
            max_over_time(pve_backup_finished_timestamp_seconds{backup_job=~"fcos-(backblaze|storj)",result="info"}[30h])
          ) >= bool (time() - 30 * 3600)
        )
        or label_set(vector(0), "backup_job", "fcos-backblaze")
        or label_set(vector(0), "backup_job", "fcos-storj")
      PROMQL
      condition = "$A == 0"
      pending   = null
      panel_id  = null
      summary   = "No successful backup for {{ $labels.backup_job }} in the last 30 hours"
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
    no_data_state  = "NoData"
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
        datasource_uid = data.grafana_data_source.prometheus.uid
        query_type     = null
        source         = false
        relative_time_range = {
          from = "10m0s"
          to   = "0s"
        }
        model = jsonencode({
          expr          = trimspace(each.value.query)
          refId         = "A"
          instant       = true
          range         = false
          intervalMs    = 1000
          maxDataPoints = 43200
        })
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
