# Credentials come from the environment, never from tfvars. Bind mounts,
# device passthrough and idmaps are root@pam-only in Proxmox, so pick one:
#
#   a) root password:
#        export PROXMOX_VE_USERNAME=root@pam PROXMOX_VE_PASSWORD=...
#   b) API token, elevated to root@pam over SSH for those calls:
#        export PROXMOX_VE_API_TOKEN='root@pam!plexmox=<secret>'
#        export PROXMOX_VE_SSH_ROOT_TICKET=true PROXMOX_VE_SSH_USERNAME=root
#        export PROXMOX_VE_SSH_AGENT=true   # or PROXMOX_VE_SSH_PRIVATE_KEY="$(cat ~/.ssh/key)"
provider "proxmox" {
  endpoint = var.proxmox_endpoint
  insecure = var.proxmox_insecure
}
