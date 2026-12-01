#!/usr/bin/env bash
set -euo pipefail

PROJECT="$HOME/Fedora-Pop-OSRemix"
ISO="$PROJECT/build/Fedora-Pop-45.iso"
OUT="$PROJECT/build/vm-tests"
DISK="$OUT/remix-test-002.qcow2"

MODE="${1:-install}"

mkdir -p "$OUT"

for tool in qemu-system-x86_64 qemu-img; do
    command -v "$tool" >/dev/null || {
        echo "[FAIL] Missing $tool"
        exit 1
    }
done

if [[ ! -r /dev/kvm || ! -w /dev/kvm ]]; then
    echo "[FAIL] KVM is not accessible"
    exit 1
fi

ARGS=(
    -machine q35,accel=kvm
    -cpu host
    -m 8192
    -smp 6
    -device virtio-vga
    -nic none
    -display gtk
)

case "$MODE" in
    install)
        if [[ ! -s "$ISO" ]]; then
            echo "[FAIL] ISO missing: $ISO"
            exit 1
        fi

        if [[ -e "$DISK" ]]; then
            echo "[STOP] Test disk already exists."
            echo "Preserving existing disk: $DISK"
            exit 1
        fi

        qemu-img create -f qcow2 "$DISK" 64G

        exec qemu-system-x86_64 \
            "${ARGS[@]}" \
            -drive "file=$DISK,format=qcow2,if=virtio" \
            -cdrom "$ISO" \
            -boot order=d \
            -serial "file:$OUT/install-002.log"
        ;;

    boot)
        if [[ ! -s "$DISK" ]]; then
            echo "[FAIL] Installed disk missing"
            exit 1
        fi

        exec qemu-system-x86_64 \
            "${ARGS[@]}" \
            -drive "file=$DISK,format=qcow2,if=virtio" \
            -boot order=c \
            -serial "file:$OUT/installed-002.log"
        ;;

    *)
        echo "Usage: $0 install|boot"
        exit 1
        ;;
esac
