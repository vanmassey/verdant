#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="${ROOT:-$PWD/out/rootfs}"
[[ -d "$ROOT" ]] || { echo "Missing rootfs: $ROOT" >&2; exit 1; }

for path in etc/os-release usr/bin/apt-get usr/bin/dpkg-query usr/bin/systemctl usr/share/verdant/release usr/bin/verdant-welcome usr/bin/calamares etc/calamares/settings.conf etc/calamares/modules/unpackfs.conf usr/share/backgrounds/verdant/verdant-wallpaper.svg etc/lightdm/lightdm.conf.d/50-verdant-live.conf etc/sudoers.d/90-verdant-live etc/polkit-1/rules.d/49-verdant-live-calamares.rules; do
  [[ -e "$ROOT/$path" ]] || { echo "Missing expected path: $path" >&2; exit 1; }
done
grep -q '^ID=verdant$' "$ROOT/etc/os-release"
grep -q '^Distribution=Verdant Linuxgrep -q 'mate-desktop-environment' "$ROOT/var/lib/dpkg/status" || {
  echo "MATE packages were not found in dpkg status." >&2
  exit 1
}
chroot "$ROOT" dpkg --audit
echo "Rootfs validation passed. This does not prove bootability."
 "$ROOT/usr/share/verdant/release"
grep -q '^username: verdantgrep -q 'mate-desktop-environment' "$ROOT/var/lib/dpkg/status" || {
  echo "MATE packages were not found in dpkg status." >&2
  exit 1
}
chroot "$ROOT" dpkg --audit
echo "Rootfs validation passed. This does not prove bootability."
 "$ROOT/etc/calamares/modules/removeuser.conf"
grep -q 'filesystem.squashfs' "$ROOT/etc/calamares/modules/unpackfs.conf"
grep -q 'mate-desktop-environment' "$ROOT/var/lib/dpkg/status" || {
  echo "MATE packages were not found in dpkg status." >&2
  exit 1
}
chroot "$ROOT" dpkg --audit
echo "Rootfs validation passed. This does not prove bootability."
