#!/usr/bin/env bash
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends \
  systemd-sysv systemd-resolved dbus udev \
  linux-image-amd64 initramfs-tools grub-efi-amd64 grub-common efibootmgr \
  mate-desktop-environment-core mate-desktop-environment-extras \
  lightdm lightdm-gtk-greeter network-manager network-manager-gnome mate-polkit \
  sudo dbus-x11 polkitd pkexec udisks2 gvfs gvfs-backends \
  firefox-esr libreoffice-writer libreoffice-calc libreoffice-impress \
  atril engrampa eom pluma mate-system-monitor \
  fonts-dejavu fonts-liberation fonts-noto-core fonts-noto-color-emoji \
  pipewire pipewire-pulse pipewire-alsa wireplumber pavucontrol cups \
  ca-certificates curl less nano vim-tiny \
  locales tzdata dconf-cli dconf-service python3-gi gir1.2-gtk-3.0 synaptic mate-control-center calamares squashfs-tools rsync

# Ensure the generated initramfs contains the storage and overlay drivers
# needed before the live root filesystem is available. These modules are part
# of the Debian kernel package and are intentionally listed explicitly.
install -d -m 0755 /etc/initramfs-tools
cat > /etc/initramfs-tools/modules <<'INITRAMFS_MODULES'
overlay
squashfs
loop
isofs
sr_mod
sd_mod
usb_storage
uas
xhci_pci
ahci
virtio_pci
virtio_blk
virtio_scsi
INITRAMFS_MODULES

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
install -d -m 0755 /etc/dconf/profile /etc/dconf/db/local.d
cat > /etc/dconf/profile/user <<'PROFILE'
user-db:user
system-db:local
PROFILE
cat > /etc/dconf/db/local.d/01-verdant <<'DCONF'
[org/mate/background]
picture-filename='/usr/share/backgrounds/verdant/verdant-wallpaper.svg'
picture-options='zoom'
primary-color='#092b2a'
secondary-color='#123c39'
DCONF

apt-get clean
rm -rf /var/lib/apt/lists/*
