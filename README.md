# Verdant Linux

**A Debian-based desktop distribution built around a polished, approachable MATE experience.**

Verdant is an independent Linux distribution project for everyday computing. It aims to combine the familiarity of a traditional desktop with careful defaults, transparent engineering, accessible design, and a reliable update story.

## Status

**Early development. The live ISO pipeline and Calamares installer configuration are experimental and have not been verified as a usable release.** Do not treat this repository as a production-ready operating system.

## Direction

- **Base:** Debian Stable, initially amd64.
- **Desktop:** MATE, configured for a coherent, traditional desktop.
- **Build:** Verdant-owned scripts orchestrate root filesystem creation and image assembly. Debian packages remain upstream components; Verdant is responsible for integration, configuration, testing, and release engineering.
- **Software policy:** Begin with Debian's `main` component and audit the complete shipped system before making free-software compliance claims.
- **Identity:** Original branding, artwork, defaults, and documentation. Verdant is not affiliated with Linux Mint or Debian.

## Build pipeline

The planned pipeline is deliberately explicit:

1. Create a minimal Debian root filesystem with `debootstrap`.
2. Install and configure the desktop and system packages in a chroot.
3. Validate package state and emit a package manifest.
4. Build a compressed root filesystem, live boot path, initramfs, and UEFI bootable ISO.
5. Boot-test the image in a virtual machine.
6. Validate the Calamares installation flow on disposable UEFI virtual disks before any public release.

The repository now includes an experimental UEFI ISO assembler, QEMU smoke-test script, and Calamares installer configuration. They still need to pass CI and demonstrate successful live boot and installation. See [Live image](docs/LIVE-IMAGE.md), [Installer](docs/INSTALLER.md), and [Testing](docs/TESTING.md).

## Current development

See [Architecture](docs/ARCHITECTURE.md), [Product direction](docs/PRODUCT-DIRECTION.md), [Live image](docs/LIVE-IMAGE.md), [Installer](docs/INSTALLER.md), [Testing](docs/TESTING.md), and [Roadmap](docs/ROADMAP.md).

The root filesystem builder requires root privileges and should be run in a disposable Debian or Ubuntu build VM:

```bash
sudo apt-get update
sudo apt-get install -y debootstrap
sudo bash scripts/build-rootfs.sh
sudo bash scripts/validate-rootfs.sh
```

The initial build may require package-list adjustments as Debian Stable evolves. Build artifacts are large and should be produced in CI or a disposable build environment, not committed to Git.

## License

The repository currently includes the GNU General Public License v3.0. Third-party packages and assets retain their own licenses. Before distributing a system image, Verdant must publish an accurate inventory of included components and their license obligations.
