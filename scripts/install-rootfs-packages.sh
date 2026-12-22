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
  lightdm lightdm-gtk-greeter network-manager network-manager-gnome \
  sudo dbus-x11 polkitd pkexec udisks2 gvfs gvfs-backends \
  firefox-esr libreoffice-writer libreoffice-calc libreoffice-impress \
  atril engrampa eom pluma mate-system-monitor \
  fonts-dejavu fonts-liberation fonts-noto-core fonts-noto-color-emoji \
  pipewire wireplumber pavucontrol cups \
  ca-certificates curl less nano vim-tiny \
  locales tzdata

# Configure an unprivileged account for the live session. The image is
# RAM-backed; the installer must later create a separate installed-system setup.
if ! id verdant >/dev/null 2>&1; then
  useradd --create-home --uid 1000 --shell /bin/bash --groups sudo,audio,video verdant
fi
passwd --lock verdant
install -d -m 0755 /etc/lightdm/lightdm.conf.d
cat > /etc/lightdm/lightdm.conf.d/50-verdant-live.conf <<'LIGHTDM'
[Seat:*]
autologin-user=verdant
autologin-user-timeout=0
user-session=mate
greeter-session=lightdm-gtk-greeter
LIGHTDM
install -d -m 0750 /etc/sudoers.d
cat > /etc/sudoers.d/90-verdant-live <<'SUDOERS'
verdant ALL=(ALL:ALL) NOPASSWD: ALL
SUDOERS
chmod 0440 /etc/sudoers.d/90-verdant-live
systemctl enable lightdm NetworkManager
systemctl set-default graphical.target

apt-get clean
rm -rf /var/lib/apt/lists/*
