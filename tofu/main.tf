resource "proxmox_download_file" "template" {
  count = var.template_file_id == null ? 1 : 0

  content_type = "vztmpl"
  datastore_id = var.template_datastore
  node_name    = var.node_name
  url          = var.template_url
}

# Proxmox mounts this on every node at /mnt/pve/<id>. It exists only to get
# the export mounted for the bind mount below: no subdirectories are created,
# and the content type is one nothing else uses, so no guest disks or backups
# can land on it.
resource "proxmox_storage_nfs" "media" {
  count = var.media_nfs_server == null ? 0 : 1

  id             = var.media_storage_id
  server         = var.media_nfs_server
  export         = var.media_nfs_export
  options        = var.media_nfs_options
  content        = ["snippets"]
  create_subdirs = false
}

locals {
  template_file_id = var.template_file_id != null ? var.template_file_id : proxmox_download_file.template[0].id
  media_host_path  = var.media_nfs_server != null ? "/mnt/pve/${proxmox_storage_nfs.media[0].id}" : var.media_host_path

  # Proxmox's default unprivileged mapping is container 0-65535 -> host
  # 100000-165535. Punch a 1:1 hole for the passthrough id, keeping the rest.
  passthrough_ids = { for t, id in { uid = var.passthrough_uid, gid = var.passthrough_gid } : t => id if id != null }
  idmaps = flatten([for t, id in local.passthrough_ids : [
    { type = t, container_id = 0, host_id = 100000, size = id },
    { type = t, container_id = id, host_id = id, size = 1 },
    { type = t, container_id = id + 1, host_id = 100000 + id + 1, size = 65535 - id },
  ]])
}

resource "proxmox_virtual_environment_container" "plex" {
  node_name     = var.node_name
  migrate       = true # changing node_name moves the container instead of recreating it
  vm_id         = var.vm_id
  description   = "Plex Media Server, managed by plexmox"
  tags          = var.tags
  unprivileged  = true
  start_on_boot = true
  started       = true
  protection    = var.protection

  operating_system {
    template_file_id = local.template_file_id
    type             = "debian"
  }

  cpu {
    cores = var.cores
  }

  memory {
    dedicated = var.memory_mb
    swap      = var.swap_mb
  }

  disk {
    datastore_id = var.rootfs_datastore
    size         = var.rootfs_size_gb
  }

  features {
    nesting = true
  }

  network_interface {
    name        = "eth0"
    bridge      = var.bridge
    vlan_id     = var.vlan_id
    mac_address = var.mac_address
  }

  initialization {
    hostname = var.hostname

    ip_config {
      ipv4 {
        address = var.ipv4_address
        gateway = var.ipv4_gateway
      }
    }

    user_account {
      keys = var.ssh_public_keys
    }
  }

  # The media is mounted on every node, so the bind mount is marked shared and
  # the container can migrate between nodes.
  mount_point {
    volume    = local.media_host_path
    path      = var.media_container_path
    read_only = var.media_read_only
    shared    = true
  }

  dynamic "device_passthrough" {
    for_each = var.gpu_device_path == null ? [] : [var.gpu_device_path]
    content {
      path = device_passthrough.value
      gid  = var.render_gid
      mode = "0660"
    }
  }

  # Optionally map one uid and one gid 1:1 between container and host, so Plex
  # reads and writes the media as the same owner the files already have.
  dynamic "idmap" {
    for_each = local.idmaps
    content {
      type         = idmap.value.type
      container_id = idmap.value.container_id
      host_id      = idmap.value.host_id
      size         = idmap.value.size
    }
  }

  wait_for_ip {
    ipv4 = true
  }

  lifecycle {
    precondition {
      condition     = local.media_host_path != null
      error_message = "Set media_nfs_server and media_nfs_export, or media_host_path."
    }

    # A newer template or a key rotation should never rebuild the container
    # (and throw away Plex's database).
    ignore_changes = [
      operating_system[0].template_file_id,
      initialization[0].user_account,
    ]
  }
}
