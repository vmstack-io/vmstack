# VMStack

**Self-hosted VM provisioning portal for Proxmox VE.** Students register, get approved by a teacher, and launch their own lab VMs from templates — no Proxmox access needed.

- Student self-registration with teacher approval
- Template-based VM provisioning with per-node limits
- Runs as Docker containers next to your Proxmox cluster

**Free edition:** 1 Proxmox node, up to 3 users. Need more nodes or users? See [vmstack.io](https://vmstack.io) for a Pro or Unlimited license.

## Quick start

Requirements:

- x86-64 Linux host with Docker Engine 24+ and the Compose plugin
- Network access from that host to Proxmox VE 8.x or 9.x on port 8006
- At least one VM template with cloud-init and the QEMU guest agent (see [docs/templates.md](docs/templates.md))

```bash
sudo mkdir -p /opt/vmstack && cd /opt/vmstack
sudo curl -fsSLO https://raw.githubusercontent.com/vmstack-io/vmstack/main/docker-compose.yml
sudo curl -fsSL -o .env https://raw.githubusercontent.com/vmstack-io/vmstack/main/.env.example
sudo chmod 600 .env     # .env contains your secret
sudo nano .env          # fill in the REQUIRED lines (portal URL, secrets, Proxmox, email)
sudo docker compose up -d
```

Then open the admin dashboard at `http://<host-ip>:8080/admin.html` and sign in with the `ADMIN_PASSWORD` from your `.env`. Users register and sign in at `http://<host-ip>:8080`.

Next, open **Email Settings** in the admin dashboard, enter your SMTP server and click **Send Test**: VMStack needs email for account confirmation and password resets. Using Microsoft 365? See [docs/email.md](docs/email.md).

## Proxmox API token

VMStack connects with its own Proxmox user and API token, never with root. Run on your Proxmox node as root.

**Proxmox VE 9.x**

```bash
pveum user add vmstack@pve --comment "VMStack portal"
pveum role add VMStackRole -privs "VM.Allocate VM.Clone VM.Audit VM.PowerMgmt VM.Console VM.Config.Disk VM.Config.CPU VM.Config.Memory VM.Config.Network VM.Config.Options VM.Config.Cloudinit VM.Config.CDROM VM.GuestAgent.Audit Datastore.AllocateSpace Datastore.Audit SDN.Use Sys.Audit Pool.Audit"
pveum acl modify / --users vmstack@pve --roles VMStackRole
pveum user token add vmstack@pve vmstack --privsep 0
```

**Proxmox VE 8.x** — same commands, but replace `VM.GuestAgent.Audit` with `VM.Monitor` in the role.

VMStack reads each VM's IP address through the QEMU guest agent: that needs `VM.GuestAgent.Audit` on 9.x and `VM.Monitor` on 8.x.

Copy the token secret — Proxmox shows it only once. In the admin dashboard → **Nodes**, add the node with:

| Field | Value |
|---|---|
| Node name | the exact Proxmox node name, as shown in the Proxmox tree (e.g. `pve3`) |
| API user | `vmstack@pve` |
| API token | `vmstack=<secret>` — token ID, `=`, then the secret |

Test the token from the Docker host first if adding the node fails:

```bash
curl -k -H 'Authorization: PVEAPIToken=vmstack@pve!vmstack=<secret>' https://<proxmox-ip>:8006/api2/json/nodes
```

A JSON list with your node means the token works.

Using several nodes or a cluster? See [docs/nodes.md](docs/nodes.md) (from 1.4.0): how VMStack places VMs, and how to tune the RAM budget per node.

## Pro and Unlimited licenses

| Plan | Nodes | Users | Audit log |
|---|---|---|---|
| Free | 1 | 3 | – |
| Pro | 3 | 25 | – |
| Unlimited | unlimited | unlimited | ✓ |

After purchase you receive a license key. In VMStack, open the admin dashboard → **License Info** and paste the key; no restart is needed. The server needs outbound HTTPS access to `license.vmstack.io`.

## Update

```bash
cd /opt/vmstack
sudo nano .env          # set VMSTACK_VERSION to the new version
sudo docker compose pull && sudo docker compose up -d
```

Back up first: see [docs/backup.md](docs/backup.md).

## More documentation

- [VM templates (Ubuntu, Windows 11)](docs/templates.md)
- [Email (SMTP, Microsoft 365, Gmail)](docs/email.md)
- [HTTPS with a reverse proxy](docs/https.md)
- [Backup and restore](docs/backup.md)
- [Troubleshooting](docs/troubleshooting.md)

## Support

Community support via [GitHub Discussions](https://github.com/vmstack-io/vmstack/discussions). Bugs: [Issues](https://github.com/vmstack-io/vmstack/issues).

---

VMStack is developed by [BlueSense](https://vmstack.io), Aalst, Belgium. Free to use within the limits of the Free edition; see [LICENSE](LICENSE).
