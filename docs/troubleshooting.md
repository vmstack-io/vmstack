# Troubleshooting

## The node does not connect

- From the VMStack host, test the connection: `curl -k https://<proxmox-ip>:8006` should return HTML.
- Check the token ID: it is `vmstack@pve!vmstack` (user, `!`, token name).
- The token secret is shown only once. If you lost it, delete the token and create a new one.
- Proxmox uses a self-signed certificate by default.
  <!-- TODO Yves: does VMStack accept self-signed certificates? Is there a setting? -->

## A VM starts but shows no IP address

- The template needs the QEMU guest agent installed, and *QEMU Guest Agent* enabled in its Options (see [templates.md](templates.md)).
- The role needs `VM.GuestAgent.Audit` (Proxmox VE 9) or `VM.Monitor` (Proxmox VE 8).
- The agent starts only after the VM has booted. Wait a minute after the first boot.

## All clones get the same IP address

The template still has a machine-id, so every clone sends the same DHCP client ID. Empty `/etc/machine-id` in the template (see [templates.md](templates.md)) and create the template again.

## "Permission check failed" errors

The API token is missing a privilege. Compare the role with the list in the [README](../README.md): `pveum role list | grep VMStackRole`.

## "No node has room for this template" (1.4.0)

Every node's RAM budget is full for this template. On the **Nodes** page, the *RAM budget* column shows what is allocated and why (click ⓘ). Free RAM by deleting VMs, raise the overcommit, count only VMStack's stopped VMs, or add a node. See [nodes.md](nodes.md).

## "Template not saved" (1.4.0)

When you save a template, VMStack checks every linked VMID on its node:

- *is a regular VM, not a template*: in Proxmox, right-click the VM → **Convert to template**.
- *is a container (LXC)*: VMStack deploys VMs, so link a VM template instead.
- *does not exist on this node*: check the VMID in the Proxmox tree of that node.

## Logs

```bash
cd /opt/vmstack
sudo docker compose logs -f vmstack
```

Still stuck? Ask in [GitHub Discussions](https://github.com/vmstack-io/vmstack/discussions) and include the log lines.
