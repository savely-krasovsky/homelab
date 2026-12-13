locals {
  pve_host = "pve.home.arpa"
  pbs_host = "pbs.home.arpa"
}

resource "proxmox_acme_account" "step_ca" {
  name      = "homelab-ca"
  contact   = var.site_config.email
  directory = "https://ca.${var.site_config.base_domain}/acme/homelab/directory"
}

resource "proxmox_acme_certificate" "pve" {
  account   = proxmox_acme_account.step_ca.name
  node_name = var.proxmox_config.node_name
  force     = true

  domains = [{ domain = local.pve_host }]
}
