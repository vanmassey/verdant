#!/usr/bin/env bash
# Assemble a UEFI-bootable Verdant live ISO using Verdant-owned image logic.
# Requires an already-built rootfs. This does not install Verdant to a disk.
set -Eeuo pipefail

ROOT="${ROOT:-$PWD/out/rootfs}"
OUT="${OUT:-$PWD/out/verdant-live-amd64.iso}"
WORK="${WORK:-$PWD/out/iso-work}"
LABEL="VERDANT"

if [[ "$EUID" -ne 0 ]]; then
  echo "Run with sudo; image assembly needs chroot, mounts, and root-owned SquashFS metadata." >&2
  exit 1
fi
if [[ ! -d "$ROOT/etc" || ! -f "$ROOT/etc/os-release" ]]; then
  echo "Missing root filesystem: $ROOT" >&2
  exit 1
fi
if [[ "$ROOT" == "/" || -z "$ROOT" ]]; then
  echo "Refusing unsafe ROOT path." >&2
  exit 1
fi
for cmd in chroot mount umount mountpoint mksquashfs unmkinitramfs cpio gzip xorriso grub-mkstandalone mkfs.vfat mcopy mmd; do
  command -v "$cmd" >/dev/null || { echo "Missing required tool: $cmd" >&2; exit 1; }
done
[[ ! -e "$OUT" ]] || { echo "Output already exists: $OUT (move it before rebuilding)." >&2; exit 1; }
[[ ! -e "$WORK" ]] || { echo "Work directory already exists: $WORK (remove it deliberately before rebuilding)." >&2; exit 1; }

mkdir -p "$(dirname "$OUT")" "$WORK" "$(dirname "$ROOT")"
STAGE="$WORK/iso"
UNPACK="$WORK/initrd-unpacked"
MERGED="$WORK/initrd-merged"
mkdir -p "$STAGE/live" "$STAGE/boot/grub" "$UNPACK" "$MERGED"

cleanup() {
  for d in sys proc dev/pts dev; do
    if mountpoint -q "$ROOT/$d"; then
      umount -lf "$ROOT/$d" || true
    fi
  done
}
trap cleanup EXIT

for d in dev proc sys; do mkdir -p "$ROOT/$d"; done
mount --bind /dev "$ROOT/dev"
mount --bind /dev/pts "$ROOT/dev/pts"
mount -t proc proc "$ROOT/proc"
mount -t sysfs sysfs "$ROOT/sys"

KERNEL_VERSION="$(find "$ROOT/lib/modules" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort -V | tail -n1)"
[[ -n "$KERNEL_VERSION" ]] || { echo "No installed kernel modules found in $ROOT/lib/modules." >&2; exit 1; }
KERNEL="$ROOT/boot/vmlinuz-$KERNEL_VERSION"
[[ -f "$KERNEL" ]] || { echo "Missing kernel image: $KERNEL" >&2; exit 1; }

# Generate a hardware-aware initramfs from the target's installed kernel modules,
# then replace only its /init entrypoint with Verdant's own live-overlay boot logic.
chroot "$ROOT" /usr/sbin/mkinitramfs -o /tmp/verdant-initrd.img "$KERNEL_VERSION"
cp "$ROOT/tmp/verdant-initrd.img" "$WORK/initrd.original"
rm -f "$ROOT/tmp/verdant-initrd.img"
unmkinitramfs "$WORK/initrd.original" "$UNPACK"

for part in "$UNPACK/early" "$UNPACK/main"; do
  if [[ -d "$part" ]]; then cp -a "$part/." "$MERGED/"; fi
done
install -m 0755 live/init "$MERGED/init"
mkdir -p "$MERGED/dev" "$MERGED/proc" "$MERGED/sys" "$MERGED/run"
# The chroot mounts are only needed while generating the initramfs. Unmount
# them before snapshotting the root filesystem into SquashFS.
cleanup
(
  cd "$MERGED"
  find . -print0 | cpio --null --quiet -o --format=newc --owner=0:0 | gzip -9
) > "$STAGE/live/initrd.img"

cp "$KERNEL" "$STAGE/live/vmlinuz"
mksquashfs "$ROOT" "$STAGE/live/filesystem.squashfs" -noappend -comp xz -b 1M -wildcards \
  -e 'proc/*' 'sys/*' 'dev/*' 'run/*' 'tmp/*' 'out/*'

cat > "$STAGE/boot/grub/grub.cfg" <<'GRUBCFG'
set timeout=5
set default=0
menuentry "Start Verdant (live session)" {
    search --no-floppy --label VERDANT --set=root
    linux /live/vmlinuz boot=verdant loglevel=7 console=tty0 console=ttyS0
    initrd /live/initrd.img
}
menuentry "Start Verdant (diagnostic output)" {
    search --no-floppy --label VERDANT --set=root
    linux /live/vmlinuz boot=verdant loglevel=7 console=tty0 console=ttyS0
    initrd /live/initrd.img
}
GRUBCFG

mkdir -p "$STAGE/EFI/BOOT"
grub-mkstandalone -O x86_64-efi \
  --modules="part_gpt part_msdos fat iso9660 search search_label normal configfile linux" \
  --locales="" --fonts="" \
  -o "$STAGE/EFI/BOOT/BOOTX64.EFI" \
  "boot/grub/grub.cfg=$STAGE/boot/grub/grub.cfg"

dd if=/dev/zero of="$STAGE/boot/grub/efiboot.img" bs=1M count=8 status=none
mkfs.vfat "$STAGE/boot/grub/efiboot.img" >/dev/null
mmd -i "$STAGE/boot/grub/efiboot.img" ::/EFI ::/EFI/BOOT
mcopy -i "$STAGE/boot/grub/efiboot.img" "$STAGE/EFI/BOOT/BOOTX64.EFI" ::/EFI/BOOT/BOOTX64.EFI

xorriso -as mkisofs \
  -iso-level 3 -full-iso9660-filenames -volid "$LABEL" \
  -eltorito-alt-boot -e boot/grub/efiboot.img -no-emul-boot -isohybrid-gpt-basdat \
  -output "$OUT" "$STAGE"

sha256sum "$OUT" > "$OUT.sha256"
echo "Created experimental UEFI live ISO: $OUT"
echo "SHA-256: $(cut -d' ' -f1 "$OUT.sha256")"
echo "The live image and Calamares installer are experimental; installation is untested. Use a disposable VM only."
