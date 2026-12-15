#!/usr/bin/env bash
# Boot a Windows installation ISO in a QEMU/KVM virtual machine with UEFI
# (OVMF) and give the VM a whole physical disk, so Windows is installed
# directly onto that disk (e.g. an SSD in a USB enclosure).
#
# Needs the packages qemu-kvm and edk2-ovmf on the host
# (see docs/runbooks/windows-vm.md). Runs qemu with sudo for raw disk access.
#
# The UEFI variables (boot entries) are kept per user in
# ~/.local/share/winpe/vars.fd and created from the OVMF template on first use.
#
# WARNING: everything on <disk> can be overwritten by the Windows installer.
# The script refuses mounted disks and asks for confirmation.
#
# Usage:
#   scripts/start-winpe.sh <disk> <iso>       # e.g. /dev/sda ~/Downloads/win11.iso
#   scripts/start-winpe.sh <disk>             # boot the disk without ISO
set -euo pipefail

usage() {
  sed -n '15,17p' "$0" | sed 's/^# \{0,1\}//'
  exit 2
}

[[ $# -ge 1 && $# -le 2 ]] || usage
disk="$1"
iso="${2:-}"
code=/usr/share/edk2/ovmf/OVMF_CODE.fd
template=/usr/share/edk2/ovmf/OVMF_VARS.fd
vars="${XDG_DATA_HOME:-$HOME/.local/share}/winpe/vars.fd"

command -v qemu-system-x86_64 >/dev/null || { echo "qemu-system-x86_64 missing (package qemu-kvm)." >&2; exit 1; }
[[ -r "$code" && -r "$template" ]] || { echo "OVMF firmware missing (package edk2-ovmf)." >&2; exit 1; }
[[ -b "$disk" ]] || { echo "$disk is not a block device." >&2; exit 1; }
[[ -z "$iso" || -r "$iso" ]] || { echo "$iso not readable." >&2; exit 1; }

# Refuse disks with a mounted partition (protects the running system).
if [[ -n "$(lsblk -nro MOUNTPOINTS "$disk" | tr -d '[:space:]')" ]]; then
  echo "$disk has mounted partitions, refusing:" >&2
  lsblk -o NAME,SIZE,MODEL,MOUNTPOINTS "$disk" >&2
  exit 1
fi

lsblk -o NAME,SIZE,MODEL,TRAN,FSTYPE "$disk"
read -r -p "Give this whole disk to the VM? Type 'yes': " answer
[[ "$answer" == yes ]] || { echo "Aborted."; exit 1; }

if [[ ! -e "$vars" ]]; then
  mkdir -p "$(dirname "$vars")"
  cp "$template" "$vars"
fi

args=(
  -enable-kvm -machine q35 -cpu host -m 4G
  -drive "if=pflash,format=raw,readonly=on,file=$code"
  -drive "if=pflash,format=raw,file=$vars"
  -device "ahci,id=ahci"
  -drive "file=$disk,format=raw,if=none,id=win,cache=none"
  -device "ide-hd,drive=win,bus=ahci.0"
)
[[ -n "$iso" ]] && args+=(-cdrom "$iso")

sudo qemu-system-x86_64 "${args[@]}"
