# VM templates

VMStack creates student VMs by cloning a Proxmox **template**. A template works with VMStack when it has:

- **cloud-init** — VMStack uses it to set the user, SSH key and network of each new VM
- the **QEMU guest agent** installed, and *QEMU Guest Agent* enabled in the VM options — VMStack reads the VM's IP address through it
- an **empty machine-id** — otherwise every clone gets the same DHCP client ID and therefore the same IP address

## Ubuntu 24.04 — quick way

Run [scripts/create-ubuntu-template.sh](../scripts/create-ubuntu-template.sh) on your Proxmox node as root:

```bash
curl -fsSLO https://raw.githubusercontent.com/vmstack-io/vmstack/main/scripts/create-ubuntu-template.sh
less create-ubuntu-template.sh          # always read a script before you run it as root
STORAGE=local-lvm BRIDGE=vmbr0 bash create-ubuntu-template.sh 9000
```

This downloads the official Ubuntu cloud image, installs the guest agent in it, and creates template `9000`. In VMStack, add template 9000 to your node.

## Ubuntu 24.04 — step by step

If you prefer to do it by hand, these are the same steps the script runs:

```bash
apt-get install -y libguestfs-tools
wget -O /tmp/noble.img https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img
virt-customize -a /tmp/noble.img --install qemu-guest-agent --truncate /etc/machine-id

qm create 9000 --name ubuntu-2404-vmstack --memory 2048 --cores 2 \
  --net0 virtio,bridge=vmbr0 --scsihw virtio-scsi-pci --ostype l26 \
  --agent enabled=1 --serial0 socket --vga serial0
qm set 9000 --scsi0 local-lvm:0,import-from=/tmp/noble.img
qm set 9000 --ide2 local-lvm:cloudinit --boot order=scsi0 --ipconfig0 ip=dhcp
qm disk resize 9000 scsi0 20G
qm template 9000
```

## Windows 11

<!-- TODO Yves: describe your Windows 11 template: cloudbase-init, VirtIO drivers + guest agent, sysprep, how the IP is set via cloud-init -->

Requirements are the same: Cloudbase-Init (the Windows version of cloud-init), the VirtIO drivers with the QEMU guest agent, and a generalized (sysprepped) image.

## Linking a template in VMStack

In the admin dashboard → **Templates**, create a template and link it to a VMID on each node where students may get it. Each node has its own copy of the template, with its own VMID. The CPU, RAM and disk size you set in VMStack are applied to every new VM, so one Proxmox template can serve several VMStack templates (for example *Ubuntu Small*, 2 GB, and *Ubuntu Large*, 4 GB).

VMStack checks each VMID when you save: it must be a VM template, not a regular VM or a container.
