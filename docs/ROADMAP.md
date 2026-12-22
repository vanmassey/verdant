# Roadmap

## 0. Distribution-owned foundation
- [x] Public repository and initial project direction
- [ ] Root filesystem build and package installation
- [ ] Root filesystem validation in CI
- [ ] Publish package manifest as a CI artifact

## 1. Experimental live image
- [x] Add SquashFS + RAM overlay image assembly script
- [x] Add Verdant-owned initramfs live-root entrypoint
- [x] Assemble a UEFI GRUB ISO with hybrid GPT layout
- [x] Add UEFI QEMU smoke-test script and CI job
- [ ] Get the full rootfs-to-ISO CI run passing
- [ ] Verify QEMU reaches the live-root handoff
- [ ] Verify the MATE desktop, networking, audio, shutdown, and reboot
- [ ] Publish an ISO checksum only after successful tests
- [ ] Consider legacy BIOS support after UEFI works

## 2. Installation
- [x] Choose Calamares and document the installer design
- [x] Add custom Calamares settings, branding, live-user removal, and package cleanup
- [ ] Test source-media access, partitioning, and UEFI bootloader installation in a disposable VM
- [ ] Verify live-only auto-login and passwordless sudo are absent from installed systems
- [ ] Test user creation, first boot, update, shutdown, and recovery using disposable virtual disks

## 3. Desktop identity and quality
- [x] Original SVG mark and wallpaper; system-wide MATE wallpaper default
- [ ] Cohesive GTK/icon theme and refined MATE panel layout
- [x] GTK first-run welcome centre with software, settings, files, and browser shortcuts
- [ ] Update workflow and recovery strategy
- [ ] Hardware and firmware policy
- [ ] Accessibility, localization, and hardware test matrix
- [ ] Security-update and release policy

## 4. Software freedom and release trust
- [ ] Audit kernel configuration, firmware, packages, fonts, documentation, and build dependencies
- [ ] Publish package and license inventory
- [ ] Establish signed releases and build provenance
- [ ] Make only evidence-backed claims about compatibility with free-software standards
