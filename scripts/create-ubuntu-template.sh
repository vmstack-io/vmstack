#!/usr/bin/env bash
# Create an Ubuntu 24.04 cloud-init template for VMStack on a Proxmox VE node.
# Usage (as root on the Proxmox node):
#   STORAGE=local-lvm BRIDGE=vmbr0 bash create-ubuntu-template.sh [VMID]
set -euo pipefail

VMID="${1:-9000}"
STORAGE="${STORAGE:-local-lvm}"
BRIDGE="${BRIDGE:-vmbr0}"
NAME="${NAME:-ubuntu-2404-vmstack}"
DISK_SIZE="${DISK_SIZE:-20G}"
IMG_URL="https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
IMG="/tmp/noble-server-cloudimg-amd64.img"

if [[ $EUID -ne 0 ]]; then echo "Run as root on the Proxmox node." >&2; exit 1; fi
if qm status "$VMID" &>/dev/null; then echo "VMID $VMID already exists. Pass another VMID." >&2; exit 1; fi

echo "==> Installing libguestfs-tools (for virt-customize)"
command -v virt-customize >/dev/null || { apt-get update -qq && apt-get install -y -qq libguestfs-tools; }

echo "==> Downloading Ubuntu 24.04 cloud image"
wget -q --show-progress -O "$IMG" "$IMG_URL"

echo "==> Installing QEMU guest agent and clearing machine-id"
virt-customize -a "$IMG" --install qemu-guest-agent --truncate /etc/machine-id

echo "==> Creating VM $VMID ($NAME)"
qm create "$VMID" --name "$NAME" --memory 2048 --cores 2 \
  --net0 "virtio,bridge=$BRIDGE" --scsihw virtio-scsi-pci --ostype l26 \
  --agent enabled=1 --serial0 socket --vga serial0
qm set "$VMID" --scsi0 "$STORAGE:0,import-from=$IMG"
qm set "$VMID" --ide2 "$STORAGE:cloudinit" --boot order=scsi0 --ipconfig0 ip=dhcp
qm disk resize "$VMID" scsi0 "$DISK_SIZE"

echo "==> Converting to template"
qm template "$VMID"
rm -f "$IMG"

echo "Done. Template $VMID ($NAME) is ready. Add it to your node in VMStack."
