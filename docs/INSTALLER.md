# Verdant installer (experimental)

Verdant uses **Calamares** as the graphical installation framework while maintaining its own distribution configuration and live-image pipeline. Calamares is available in Debian Stable and is designed to be customized by distribution maintainers; Verdant's configuration lives under `config/calamares/` and is installed into `/etc/calamares/`.

## Intended installation flow

1. The user selects language, keyboard, disk layout, and a new account in Calamares.
2. The installer reads `/run/verdant-media/live/filesystem.squashfs` from the boot medium.
3. Calamares copies the SquashFS system to the selected target filesystem.
4. The live-only LightDM auto-login configuration and passwordless-sudo file are excluded.
5. The temporary `verdant` live account is removed; the user-created account is configured.
6. The target's initramfs, services, and UEFI GRUB bootloader are configured.
7. Calamares is removed from the installed system where package operations permit it.

## Safety status

**This installer configuration is not yet validated. Do not use it on a real computer or a disk containing data you care about.** A visible installer window does not prove the installation path is safe or functional.

Before enabling installation for public use, test in a disposable UEFI virtual machine with a blank virtual disk and verify all of the following:

- the installer locates and copies the source SquashFS;
- manual and automatic partitioning behave as expected;
- installation never targets the boot medium accidentally;
- the live account, live auto-login, and passwordless-sudo rule are absent from the installed system;
- the user-selected account and password work;
- the system boots from its virtual disk after the ISO is detached;
- networking, graphics, audio, updates, shutdown, and reboot work;
- interrupted or failed installs leave clear error messages.

The current CI job focuses first on building the root filesystem and live ISO. An ISO build and live-init smoke test do not count as a successful installer test.
