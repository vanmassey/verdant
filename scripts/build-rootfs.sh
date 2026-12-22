#!/usr/bin/env bash
# Build a Verdant root filesystem from Debian packages.
# Run only in a disposable build VM; requires root privileges.
set -Eeuo pipefail

ROOT="${ROOT:-$PWD/out/rootfs}"
ARCH="${ARCH:-amd64}"
SUITE="${SUITE:-stable}"
MIRROR="${MIRROR:-https://deb.debian.org/debian}"
export DEBIAN_FRONTEND=noninteractive

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run with sudo from a disposable build VM." >&2
  exit 1
fi
if [[ "$ROOT" == "/" || -z "$ROOT" ]]; then
  echo "Refusing unsafe ROOT path: $ROOT" >&2
  exit 1
fi
if [[ -e "$ROOT" ]]; then
  echo "Target already exists: $ROOT (remove it deliberately before rebuilding)." >&2
  exit 1
fi
for cmd in debootstrap chroot mount umount mountpoint; do
  command -v "$cmd" >/dev/null || { echo "Missing required tool: $cmd" >&2; exit 1; }
done
[[ -f scripts/install-rootfs-packages.sh ]] || { echo "Run this script from the repository root." >&2; exit 1; }

mkdir -p "$(dirname "$ROOT")"
debootstrap --arch="$ARCH" --variant=minbase --components=main "$SUITE" "$ROOT" "$MIRROR"

cleanup() {
  for d in run sys proc dev/pts dev; do
    if mountpoint -q "$ROOT/$d"; then
      umount -lf "$ROOT/$d" || true
    fi
  done
}
trap cleanup EXIT

mount --bind /dev "$ROOT/dev"
mount -t devpts devpts "$ROOT/dev/pts"
mount -t proc proc "$ROOT/proc"
mount -t sysfs sysfs "$ROOT/sys"
mkdir -p "$ROOT/run"
mount -t tmpfs tmpfs "$ROOT/run"

# Avoid writing through a resolver symlink that debootstrap may have created.
rm -f "$ROOT/etc/resolv.conf"
cp -L /etc/resolv.conf "$ROOT/etc/resolv.conf"

# Use HTTP only for the initial chroot package install because a minbase
# debootstrap rootfs may not yet contain the CA bundle. APT still verifies
# signed repository metadata. Switch the finished system to HTTPS below.
BOOTSTRAP_APT_MIRROR="${MIRROR/https:/http:}"
cat > "$ROOT/etc/apt/sources.list" <<EOF
deb $BOOTSTRAP_APT_MIRROR $SUITE main
deb $BOOTSTRAP_APT_MIRROR ${SUITE}-updates main
deb http://security.debian.org/debian-security ${SUITE}-security main
EOF

cp scripts/install-rootfs-packages.sh "$ROOT/tmp/install-rootfs-packages.sh"
chmod 0755 "$ROOT/tmp/install-rootfs-packages.sh"
chroot "$ROOT" /usr/bin/env DEBIAN_FRONTEND=noninteractive /tmp/install-rootfs-packages.sh
rm -f "$ROOT/tmp/install-rootfs-packages.sh"

# Keep HTTPS sources in the completed system after ca-certificates is installed.
cat > "$ROOT/etc/apt/sources.list" <<EOF
deb $MIRROR $SUITE main
deb $MIRROR ${SUITE}-updates main
deb https://security.debian.org/debian-security ${SUITE}-security main
EOF

install -D -m 0644 config/os-release "$ROOT/etc/os-release"
install -D -m 0644 config/issue "$ROOT/etc/issue"
install -D -m 0644 config/hostname "$ROOT/etc/hostname"
install -D -m 0644 config/hosts "$ROOT/etc/hosts"
mkdir -p "$ROOT/usr/share/verdant"
install -m 0644 config/verdant-release "$ROOT/usr/share/verdant/release"
install -D -m 0644 artwork/verdant-wallpaper.svg "$ROOT/usr/share/backgrounds/verdant/verdant-wallpaper.svg"
install -D -m 0644 artwork/verdant-mark.svg "$ROOT/usr/share/icons/hicolor/scalable/apps/verdant.svg"
install -D -m 0644 artwork/verdant-mark.svg "$ROOT/usr/share/pixmaps/verdant.svg"
install -D -m 0755 desktop/verdant-welcome.py "$ROOT/usr/bin/verdant-welcome"
install -D -m 0644 config/verdant-welcome.desktop "$ROOT/usr/share/applications/verdant-welcome.desktop"
install -D -m 0644 config/verdant-welcome-autostart.desktop "$ROOT/etc/xdg/autostart/verdant-welcome.desktop"
install -D -m 0644 config/verdant-installer.desktop "$ROOT/usr/share/applications/verdant-installer.desktop"
install -D -m 0644 config/polkit/49-verdant-live-calamares.rules "$ROOT/etc/polkit-1/rules.d/49-verdant-live-calamares.rules"
install -D -m 0644 config/calamares/settings.conf "$ROOT/etc/calamares/settings.conf"
for module_config in config/calamares/modules/*.conf; do
  install -D -m 0644 "$module_config" "$ROOT/etc/calamares/modules/$(basename "$module_config")"
done
install -D -m 0644 config/calamares/branding/verdant/branding.desc "$ROOT/etc/calamares/branding/verdant/branding.desc"
install -D -m 0644 artwork/verdant-mark.svg "$ROOT/etc/calamares/branding/verdant/verdant-mark.svg"
chroot "$ROOT" dconf update

# Enable the desktop and network services for the eventual live/installed system.
systemctl --root="$ROOT" enable NetworkManager.service lightdm.service systemd-resolved.service
systemctl --root="$ROOT" set-default graphical.target

# systemd-resolved creates this target at runtime. Never retain the builder's DNS.
rm -f "$ROOT/etc/resolv.conf"
ln -s /run/systemd/resolve/stub-resolv.conf "$ROOT/etc/resolv.conf"

# Keep dpkg-query format specifiers literal for the chroot command.
# shellcheck disable=SC2016
chroot "$ROOT" dpkg-query -W -f='${binary:Package}\t${Version}\n' | sort > "$(dirname "$ROOT")/package-manifest.tsv"
echo "Root filesystem created at: $ROOT"
echo "Package manifest: $(dirname "$ROOT")/package-manifest.tsv"
echo "This is not a bootable ISO; live boot and image assembly are separate stages."
