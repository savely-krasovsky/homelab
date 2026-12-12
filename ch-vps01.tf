locals {
  gatus_secrets = {
    for name in [
      "gatus-telegram-token",
      "gatus-oauth2-client-secret",
      "gatus-remnawave-api-token",
      "gatus-remnawave-subscription-path",
      "gatus-healthchecks-ping-url",
    ] : name => var.secret_config.gatus[name]
  }

  gatus_settings = merge(var.gatus_config, {
    oauth2_client_id = pocketid_client.gatus.id
  })

  gatus_config_path = abspath("${var.gatus_config.output_directory}/config.yml")
  gatus_config = templatefile("${path.module}/ch-vps01/gatus/config.yml.tftpl", merge(local.gatus_settings, {
    base_domain                 = var.site_config.base_domain
    telegram_token              = ephemeral.bitwarden_secret.gatus["gatus-telegram-token"].value
    oauth2_client_secret        = ephemeral.bitwarden_secret.gatus["gatus-oauth2-client-secret"].value
    remnawave_api_token         = ephemeral.bitwarden_secret.gatus["gatus-remnawave-api-token"].value
    remnawave_subscription_path = ephemeral.bitwarden_secret.gatus["gatus-remnawave-subscription-path"].value
    healthchecks_ping_url       = ephemeral.bitwarden_secret.gatus["gatus-healthchecks-ping-url"].value
  }))
}

ephemeral "bitwarden_secret" "gatus" {
  for_each = local.gatus_secrets
  id       = each.value.id
}

# Provisioner environments accept ephemeral values; local_sensitive_file does not.
resource "terraform_data" "gatus_config" {
  triggers_replace = {
    template_sha256 = filesha256("${path.module}/ch-vps01/gatus/config.yml.tftpl")
    base_domain     = var.site_config.base_domain
    settings        = local.gatus_settings
    secrets         = local.gatus_secrets
  }

  provisioner "local-exec" {
    command = <<-EOT
      set -eu
      umask 077
      mkdir -p -- "$(dirname -- "$GATUS_CONFIG_PATH")"
      temporary=$(mktemp "$GATUS_CONFIG_PATH.XXXXXX")
      trap 'rm -f -- "$temporary"' EXIT
      printf '%s' "$GATUS_CONFIG" > "$temporary"
      mv -f -- "$temporary" "$GATUS_CONFIG_PATH"
    EOT
    environment = {
      GATUS_CONFIG      = local.gatus_config
      GATUS_CONFIG_PATH = local.gatus_config_path
    }
  }
}

output "gatus_config_path" {
  description = "Absolute path to the locally rendered Gatus configuration."
  value       = local.gatus_config_path
  depends_on  = [terraform_data.gatus_config]
}
