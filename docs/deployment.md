# Deployment

## Setup

Start with a Proxmox VE host, [prepared ZFS storage](storage.md) and a separate
Proxmox Backup Server VM. This configuration assumes working DNS, CA trust and
access to Proxmox, Bitwarden, Cloudflare, Pocket ID and Grafana.

1. Copy [terraform.tfvars.example](../terraform.tfvars.example) to `terraform.tfvars`,
   run `chmod 600 terraform.tfvars` and replace the example values.
2. Load the Proxmox SSH key into the agent. Use separate keys for `core`,
   `homelab` and `root`. Restrict the root key to the deployment source address
   as seen by the VM.
3. From the repository root, run these commands with the OpenTofu version
   required by [main.tf](../main.tf).

```sh
tofu init
tofu validate
tofu plan
```

Review the plan before running `tofu apply`. The system Quadlet provider checks
`system_ssh_host` against `~/.ssh/known_hosts`. The rootless provider skips host
key verification.

## Application updates

Register each app's [configuration files](../configs/), systemd units and
secret names in [deployment.tf](../deployment.tf). List shared secrets in every
consumer. Changing the [common container defaults](../configs/containers/systemd/container.d/10-restart.conf)
redeploys every app with containers. [Renovate](../renovate.json) tracks image
and provider updates.

## Secret rotation

Update the value in Bitwarden, bump its `revision` in `secret_config.podman`,
`secret_config.gatus` or `secret_config.proxmox_acme_cloudflare_token` and apply.
For Gatus, [upload the rendered configuration](gatus.md) separately.

## VM replacement

Changes to the [Ignition configuration](../butane/fcos.yml.tftpl) replace the
Fedora CoreOS VM and its OS disk. Keep the OpenTofu state and review the plan
while the current VM is reachable. Confirm that the existing data disk and
shares will be reattached.

To plan a manual replacement, run

```sh
tofu plan -replace=proxmox_virtual_environment_vm.fcos
```

Apply with the same `-replace` argument after reviewing the plan. Verify the
new SSH host key through the Proxmox console before trusting it.
