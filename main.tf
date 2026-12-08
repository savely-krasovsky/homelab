terraform {
  required_version = ">= 1.11.0"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.125.1"
    }
    bitwarden = {
      source  = "maxlaverse/bitwarden"
      version = "0.24.0"
    }
    ct = {
      source  = "poseidon/ct"
      version = "0.14.0"
    }
    grafana = {
      source  = "grafana/grafana"
      version = "4.57.0"
    }
    http = {
      source  = "hashicorp/http"
      version = "3.6.3"
    }
    quadlet = {
      source  = "registry.terraform.io/savely-krasovsky/quadlet"
      version = "0.4.4"
    }
  }
}

provider "bitwarden" {
  access_token          = var.bws_access_token
  client_implementation = "embedded"
}

ephemeral "bitwarden_secret" "proxmox_password" {
  id = var.secret_config.proxmox_password.id
}

ephemeral "bitwarden_secret" "grafana_service_account_token" {
  id = var.secret_config.grafana_service_account_token.id
}

ephemeral "bitwarden_secret" "containers" {
  for_each = local.podman_secrets
  id       = each.value.id
}

provider "grafana" {
  url  = "https://grafana.${var.site_config.base_domain}"
  auth = ephemeral.bitwarden_secret.grafana_service_account_token.value
}

provider "proxmox" {
  endpoint = var.proxmox_config.endpoint

  # This configuration uses Proxmox operations restricted to root@pam.
  username = "root@pam"
  password = ephemeral.bitwarden_secret.proxmox_password.value

  ssh {
    agent = true
  }
}

provider "quadlet" {
  host                         = var.network_config.fcos_ip
  user                         = "homelab"
  private_key_file             = pathexpand(var.deployment_config.ssh_private_key_path)
  insecure_skip_host_key_check = true
}
