#!/usr/bin/env bash
# Smoke-test that the experimental ISO reaches Verdant's live-root handoff in UEFI QEMU.
set -Eeuo pipefail
ISO="${ISO:-$PWD/out/verdant-live-amd64.iso}"
LOG="${LOG:-$PWD/out/qemu-live-boot.log}"
OVMF="${OVMF:-}"
if [[ -z "$OVMF" ]]; then
  for candidate in /usr/share/OVMF/OVMF_CODE_4M.fd /usr/share/OVMF/OVMF_CODE.fd; do
    if [[ -f "$candidate" ]]; then
      OVMF="$candidate"
      break
    fi
  done
fi
TIMEOUT_SECONDS="${TIMEOUT_SECONDS:-180}"

[[ -f "$ISO" ]] || { echo "ISO not found: $ISO" >&2; exit 1; }
[[ -f "$OVMF" ]] || { echo "OVMF firmware not found: $OVMF" >&2; exit 1; }
command -v qemu-system-x86_64 >/dev/null || { echo "Missing qemu-system-x86_64." >&2; exit 1; }
command -v timeout >/dev/null || { echo "Missing timeout command." >&2; exit 1; }
mkdir -p "$(dirname "$LOG")"
rm -f "$LOG"

set +e
timeout "$TIMEOUT_SECONDS" qemu-system-x86_64 \
  -machine q35,accel=tcg -m 4096 -smp 2 \
  -bios "$OVMF" -cdrom "$ISO" -boot d \
  -display none -serial "file:$LOG" -monitor none -no-reboot
qemu_status=$?
set -e

if grep -q "Verdant live system starting." "$LOG"; then
  echo "UEFI live-init smoke test passed (the live overlay reached switch_root)."
  echo "Serial log: $LOG"
  exit 0
fi

echo "UEFI live-init smoke test failed (QEMU exit=$qemu_status). Last serial output:" >&2
tail -n 100 "$LOG" >&2 || true
exit 1
