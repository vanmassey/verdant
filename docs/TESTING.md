# Testing Verdant

## UEFI live boot smoke test

After building `out/verdant-live-amd64.iso`, install QEMU and OVMF on a disposable Debian/Ubuntu test host:

```bash
sudo apt-get update
sudo apt-get install -y qemu-system-x86 ovmf
sudo env ISO="$PWD/out/verdant-live-amd64.iso" bash scripts/test-live-iso-qemu.sh
```

The smoke test starts QEMU with UEFI firmware and waits up to 180 seconds for the custom initramfs to find the ISO, mount SquashFS, create the writable overlay, and reach the live-root handoff. It records serial output at `out/qemu-live-boot.log`.

**A passing smoke test is not a full desktop or installer test.** It does not validate real hardware, Wi-Fi, sound, suspend, accessibility, shutdown, or installation to disk. Run full GUI testing in a disposable VM before publishing any ISO as suitable for users.
