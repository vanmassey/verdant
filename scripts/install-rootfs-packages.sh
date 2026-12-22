#!/usr/bin/env bash
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends \
  systemd-sysv systemd-resolved dbus udev \
  linux-image-amd64 initramfs-tools \
  grub-pc-bin grub-efi-amd64-bin grub-common \
  xorriso squashfs-tools dosfstools mtools parted \
  mate-desktop-environment-core mate-desktop-environment-extras \
  lightdm network-manager network-manager-gnome \
  sudo dbus-x11 polkitd pkexec udisks2 gvfs gvfs-backends \
  firefox-esr libreoffice-writer libreoffice-calc libreoffice-impress \
  atril engrampa eom pluma mate-system-monitor \
  fonts-dejavu fonts-liberation fonts-noto-core fonts-noto-color-emoji \
  pipewire wireplumber pavucontrol cups \
  ca-certificates curl less nano vim-tiny \
  locales tzdata

apt-get clean
rm -rf /var/lib/apt/lists/*
