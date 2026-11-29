# Credentials come from the environment, never from tfvars. Bind mounts and
# device passthrough are root@pam-only operations in Proxmox, so pick one:
#
#   a) root password:
#        export PROXMOX_VE_USERNAME=root@pam PROXMOX_VE_PASSWORD=...
#   b) API token, elevated to root@pam over SSH for those calls:
#        export PROXMOX_VE_API_TOKEN='root@pam!plexmox=<secret>'
#        export PROXMOX_VE_SSH_ROOT_TICKET=true   # needs `ssh root@<node>` via your agent
provider "proxmox" {
  endpoint = var.proxmox_endpoint
  insecure = var.proxmox_insecure

  ssh {
    agent    = true
    username = "root"
  }
}
