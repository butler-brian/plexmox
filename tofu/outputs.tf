output "vm_id" {
  value = proxmox_virtual_environment_container.plex.vm_id
}

output "ipv4" {
  description = "The container's IPv4 addresses per interface."
  value       = proxmox_virtual_environment_container.plex.ipv4
}
