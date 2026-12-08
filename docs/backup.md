# Backup and restore

All VMStack data (users, settings, license) lives in the Docker volume `vmstack-data`. Your `.env` file holds the secret. Back up both.

<!-- TODO Yves: confirm what is stored in /data (SQLite database? uploaded files?) -->

## Backup

```bash
cd /opt/vmstack
sudo docker compose stop
sudo docker run --rm -v vmstack_vmstack-data:/data -v "$PWD":/backup alpine \
  tar czf /backup/vmstack-data-$(date +%F).tar.gz -C /data .
sudo cp .env .env.backup-$(date +%F)
sudo docker compose start
```

The volume name is `<folder>_vmstack-data`; with the folder `/opt/vmstack` that is `vmstack_vmstack-data`. Check with `sudo docker volume ls`.

## Restore

```bash
cd /opt/vmstack
sudo docker compose down
sudo docker run --rm -v vmstack_vmstack-data:/data -v "$PWD":/backup alpine \
  sh -c "rm -rf /data/* && tar xzf /backup/vmstack-data-YYYY-MM-DD.tar.gz -C /data"
sudo docker compose up -d
```

Student VMs live on Proxmox, not in VMStack: back them up with Proxmox Backup Server or `vzdump` as usual.
