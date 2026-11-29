variable "proxmox_endpoint" {
  description = "Proxmox VE API URL, e.g. https://pve1.example.lan:8006/"
  type        = string
}

variable "proxmox_insecure" {
  description = "Skip TLS verification (Proxmox ships a self-signed certificate)."
  type        = bool
  default     = true
}

variable "node_name" {
  description = "Proxmox node to create the container on."
  type        = string
}

variable "vm_id" {
  description = "Container ID. null lets Proxmox pick the next free one."
  type        = number
  default     = null
}

variable "hostname" {
  description = "Container hostname. Plex shows this as the server name unless FriendlyName is set in Preferences.xml."
  type        = string
  default     = "plex"
}

variable "cores" {
  type    = number
  default = 4
}

variable "memory_mb" {
  type    = number
  default = 4096
}

variable "swap_mb" {
  type    = number
  default = 512
}

variable "rootfs_datastore" {
  description = "Datastore for the container's root disk, which also holds Plex's database and metadata. Keep it local: Plex's SQLite database must not live on NFS."
  type        = string
  default     = "local-lvm"
}

variable "rootfs_size_gb" {
  type    = number
  default = 32
}

variable "template_file_id" {
  description = "Existing LXC template to use, e.g. \"local:vztmpl/debian-13-standard_13.6-1_amd64.tar.zst\". null downloads template_url instead."
  type        = string
  default     = null
}

variable "template_datastore" {
  description = "Datastore to download the template into (needs the 'Container template' content type)."
  type        = string
  default     = "local"
}

variable "template_url" {
  description = "LXC template to download when template_file_id is null. Changing it later does not rebuild an existing container."
  type        = string
  default     = "http://download.proxmox.com/images/system/debian-13-standard_13.6-1_amd64.tar.zst"
}

variable "bridge" {
  type    = string
  default = "vmbr0"
}

variable "vlan_id" {
  description = "VLAN tag for the container's NIC. null for untagged."
  type        = number
  default     = null
}

variable "mac_address" {
  description = "Fixed MAC address, handy for a DHCP reservation. null lets Proxmox generate one."
  type        = string
  default     = null
}

variable "ipv4_address" {
  description = "\"dhcp\" or a CIDR address such as \"192.0.2.50/24\"."
  type        = string
  default     = "dhcp"
}

variable "ipv4_gateway" {
  description = "Gateway when ipv4_address is static."
  type        = string
  default     = null
}

variable "ssh_public_keys" {
  description = "Public keys installed for root in the container, so Ansible can connect."
  type        = list(string)
}

variable "media_nfs_server" {
  description = "NFS server holding the media. Proxmox mounts the export on every node as storage media_storage_id. null to use media_host_path instead."
  type        = string
  default     = null
}

variable "media_nfs_export" {
  description = "NFS export path on media_nfs_server, e.g. \"/export/media\"."
  type        = string
  default     = null
}

variable "media_nfs_options" {
  description = "NFS mount options, e.g. \"vers=4.1\". null for Proxmox's defaults."
  type        = string
  default     = null
}

variable "media_storage_id" {
  description = "Name of the Proxmox storage created for the media export (mounted at /mnt/pve/<id>)."
  type        = string
  default     = "media"
}

variable "media_host_path" {
  description = "Host directory to bind-mount when media_nfs_server is null. It must exist on every node the container may run on."
  type        = string
  default     = null
}

variable "media_container_path" {
  description = "Where the media appears inside the container. When migrating, match the old server's library paths so no library needs editing."
  type        = string
  default     = "/mnt/plex/media"
}

variable "media_read_only" {
  description = "Mount media read-only. Leave false if Plex is allowed to delete media or save subtitles next to it."
  type        = bool
  default     = false
}

variable "passthrough_uid" {
  description = "Map this uid 1:1 between container and host (instead of +100000), so Plex owns media files as this uid on NFS. Must equal plex_uid in Ansible and be allowed in the hosts' /etc/subuid (the proxmox_host role does that). null disables."
  type        = number
  default     = null
}

variable "passthrough_gid" {
  description = "Like passthrough_uid, for the group. Must equal plex_gid in Ansible."
  type        = number
  default     = null
}

variable "gpu_device_path" {
  description = "Host render node to pass through for hardware transcoding. null disables passthrough."
  type        = string
  default     = "/dev/dri/renderD128"
}

variable "render_gid" {
  description = "Group ID (inside the container) that owns the passed-through render node. Must equal plex_render_gid in the Ansible inventory."
  type        = number
  default     = 992
}

variable "protection" {
  description = "Set Proxmox's protection flag so the container cannot be removed (including by `tofu destroy`) until it is cleared."
  type        = bool
  default     = false
}

variable "tags" {
  type    = list(string)
  default = ["plex", "plexmox"]
}
