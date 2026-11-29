# Migrating an existing Plex server

A Plex server's identity (libraries, watch history, users and shares) lives in its data directory. Copying that directory into the container moves the server, and clients carry on as before.

On Debian/Ubuntu apt installs the data directory is:

```
/var/lib/plexmediaserver/Library/Application Support/Plex Media Server
```

## Before you start

- Set `media_container_path` to the path the old server's libraries use, so no library needs editing.
- Install the same Plex version as the old server, or newer.
- Don't claim the new server.

## Steps

Never run both servers at once.

On the old server:

```sh
sudo systemctl disable --now plexmediaserver
cd "/var/lib/plexmediaserver/Library/Application Support"
sudo tar --exclude='Plex Media Server/Cache' -czf /tmp/plex-data.tgz "Plex Media Server"
```

Copy `plex-data.tgz` to the container, then in the container:

```sh
systemctl stop plexmediaserver
cd "/var/lib/plexmediaserver/Library/Application Support"
rm -rf "Plex Media Server"
tar -xzf /root/plex-data.tgz
chown -R plex:plex "Plex Media Server"
systemctl start plexmediaserver
```

If the old server had no `FriendlyName` in `Preferences.xml`, Plex shows the hostname as the server name. To keep the old name, set `FriendlyName="..."` in `Preferences.xml` before starting Plex.

If remote access uses a manual port forward, point it at the container's IP.
