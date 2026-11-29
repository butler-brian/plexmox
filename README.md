# plexmox

Plex Media Server in an unprivileged Proxmox VE LXC container, as code.

- **OpenTofu** ([bpg/proxmox](https://registry.terraform.io/providers/bpg/proxmox/latest)) creates a Debian 13 container with the media directory bind-mounted in and, optionally, a GPU render node passed through for hardware transcoding.
- **Ansible** mounts the media NFS export on the Proxmox hosts and installs Plex from Plex's apt repository.

## Requirements

- Proxmox VE 8.2+
- Media on an NFS export the Proxmox hosts can mount
- [OpenTofu](https://opentofu.org/) 1.8+ and [uv](https://docs.astral.sh/uv/)

## Usage

```sh
# 1. Mount the media export on the Proxmox hosts
cd ansible
cp inventory.example.yml inventory.yml       # edit
uv run ansible-galaxy collection install -r requirements.yml
uv run ansible-playbook site.yml --limit proxmox_hosts

# 2. Create the container
cd ../tofu
cp terraform.tfvars.example terraform.tfvars # edit
export PROXMOX_VE_USERNAME=root@pam PROXMOX_VE_PASSWORD=...
tofu init && tofu apply

# 3. Install Plex (put the container's IP from `tofu output ipv4` in inventory.yml)
cd ../ansible
uv run ansible-playbook site.yml --limit plex_servers
```

Then claim the server at `http://<container-ip>:32400/web`, or [migrate an existing one](docs/migrating.md).

## Notes

- **Credentials:** bind mounts and device passthrough are `root@pam`-only in Proxmox. Use the root password, or an API token with `PROXMOX_VE_SSH_ROOT_TICKET=true` (see `tofu/providers.tf`).
- **Media permissions:** in an unprivileged container, a container uid appears on the host as that uid + 100000. To have Plex own the media as an existing uid/gid instead (e.g. the one an old server wrote with), set `passthrough_uid`/`passthrough_gid` in tofu and the matching `proxmox_host_passthrough_*` and `plex_uid`/`plex_gid` in Ansible.
- **GPU:** `gpu_device_path` defaults to `/dev/dri/renderD128`, the first GPU. On hosts with several GPUs, use a stable path from `/dev/dri/by-path/`, or set it to `null` to disable passthrough. `render_gid` (tofu) and `plex_render_gid` (Ansible) must match.
- **Plex's data** lives on the container's root disk. Keep it on local storage: Plex's SQLite database must not live on NFS.
- **Rebuild safety:** changing the template or SSH keys after creation doesn't rebuild the container.

## License

MIT
