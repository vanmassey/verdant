# Roadmap

## 0. Distribution-owned foundation
- [x] Public repository and initial project direction
- [ ] Root filesystem build and package installation
- [ ] Root filesystem validation in CI
- [ ] Publish package manifest as a CI artifact

## 1. Bootable live image
- [ ] Produce kernel and initramfs artifacts
- [ ] Build compressed root filesystem
- [ ] Implement live initramfs mounting and writable overlay
- [ ] Configure UEFI bootloader and build ISO
- [ ] Boot-test in QEMU and publish checksum
- [ ] Add legacy BIOS support only after explicit testing

## 2. Installation
- [ ] Choose and document installer design
- [ ] Implement safe partitioning and bootloader installation
- [ ] Create users and configure first boot
- [ ] Test install, reboot, update, and recovery using disposable virtual disks

## 3. Desktop identity and quality
- [ ] Original logo, wallpaper, theme, and MATE panel layout
- [ ] First-run welcome centre
- [ ] Update workflow and recovery strategy
- [ ] Hardware and firmware policy
- [ ] Accessibility, localization, and hardware test matrix
- [ ] Security-update and release policy

## 4. Software freedom and release trust
- [ ] Audit kernel configuration, firmware, packages, fonts, documentation, and build dependencies
- [ ] Publish package and license inventory
- [ ] Establish signed releases and build provenance
- [ ] Make only evidence-backed claims about compatibility with free-software standards
