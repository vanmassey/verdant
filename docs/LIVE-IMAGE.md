# Verdant live image (experimental)

The live image is assembled by Verdant scripts; this project does not use Debian Live as its image-building framework. Debian's kernel, initramfs-tools, GRUB, SquashFS, and other upstream components remain software dependencies.

## Pipeline

1. Build and validate `out/rootfs` with the rootfs scripts.
2. Generate a kernel-specific initramfs from the target root filesystem's installed modules.
3. Replace the initramfs `/init` entrypoint with `live/init`, which locates ISO media labelled `VERDANT`, mounts `live/filesystem.squashfs`, creates a RAM-backed overlay, and switches to the live root.
4. Configure the `verdant` live-session account, LightDM auto-login, graphical target, and original wallpaper; the live root is RAM-backed and changes are discarded at shutdown.
5. Compress the root filesystem with SquashFS.
6. Create a UEFI GRUB standalone image and an ISO with a hybrid GPT layout.
7. Produce a SHA-256 checksum.

## Build

Run from the repository root on a disposable Debian/Ubuntu build VM. The root filesystem must already be built. The build requires root privileges and the host packages `debootstrap`, `initramfs-tools-core`, `cpio`, `gzip`, `squashfs-tools`, `xorriso`, `grub-efi-amd64-bin`, `dosfstools`, and `mtools`.

```bash
sudo apt-get update
sudo apt-get install -y initramfs-tools-core cpio gzip squashfs-tools xorriso grub-efi-amd64-bin dosfstools mtools
sudo env ROOT="$PWD/out/rootfs" OUT="$PWD/out/verdant-live-amd64.iso" bash scripts/build-live-iso.sh
```

The script intentionally refuses to overwrite existing work/output paths. Remove or move them deliberately before rebuilding.

## Current limitations

- The live account auto-logs in as `verdant` and has passwordless `sudo` for the disposable live session. This configuration is for the RAM-backed live image only; do not deploy this root filesystem as an installed system. The future installer must create a separate secure installed-system configuration.

- This is an experimental UEFI live-image path. Legacy BIOS is not configured.
- An experimental Calamares installer configuration is included, but installation has not been tested; see [Installer](INSTALLER.md).
- Successful ISO assembly is not equivalent to successful boot. Test in a disposable UEFI VM before considering the image usable.
- The live writable layer is RAM-backed and its changes disappear at shutdown.
- Firmware, graphics, networking, accessibility, shutdown, and overlay behavior still require explicit hardware/VM testing.
