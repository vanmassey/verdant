#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="${ROOT:-$PWD/out/rootfs}"
[[ -d "$ROOT" ]] || { echo "Missing rootfs: $ROOT" >&2; exit 1; }

for path in etc/os-release usr/bin/apt-get usr/bin/dpkg-query usr/bin/systemctl usr/share/verdant/release; do
  [[ -e "$ROOT/$path" ]] || { echo "Missing expected path: $path" >&2; exit 1; }
done
grep -q '^ID=verdant$' "$ROOT/etc/os-release"
grep -q '^Distribution=Verdant Linux$' "$ROOT/usr/share/verdant/release"
grep -q 'mate-desktop-environment' "$ROOT/var/lib/dpkg/status" || {
  echo "MATE packages were not found in dpkg status." >&2
  exit 1
}
chroot "$ROOT" dpkg --audit
echo "Rootfs validation passed. This does not prove bootability."
