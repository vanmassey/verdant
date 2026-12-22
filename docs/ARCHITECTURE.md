# Verdant build architecture

## Principle

Verdant owns its build orchestration, filesystem layout, system configuration, boot integration, testing, and release process. It uses upstream tools and Debian packages where appropriate rather than reinventing lower-level components.

## Stages

### 1. Root filesystem

Use `debootstrap` to populate a target directory from Debian Stable's `main` component. Refuse to overwrite an existing rootfs directory so a rebuild cannot silently destroy prior output.

### 2. System customization

Mount the required virtual filesystems, install packages inside a chroot, configure Verdant identity, and emit a package manifest. Never copy credentials or unrelated host files into the target filesystem.

### 3. Kernel and initramfs

Install a kernel and initramfs generator, then verify that the expected kernel and initramfs artifacts exist. Define the live boot parameters explicitly.

### 4. Bootable image

Create a compressed root filesystem and implement a live boot path with a writable overlay. Assemble a bootable ISO with an explicit bootloader configuration. UEFI support is the first target; legacy BIOS support must be separately configured and tested.

### 5. Live session and installer

The live environment must mount the compressed root filesystem, provide writable runtime state, start the desktop, and support shutdown/reboot. An installer is a separate deliverable that partitions a target disk, copies or installs the system, configures boot, and creates a user. It must be tested against disposable virtual disks.

### 6. QA and release

Boot the ISO in QEMU, test desktop login, networking, audio, graphics, updates, shutdown/reboot, and installation. Publish checksums, build provenance, release notes, known issues, and a component/license inventory.

## Current boundary

The initial implementation targets rootfs creation and validation only. It must not be described as a bootable ISO or installable release until the later stages are implemented and tested.
