#!/usr/bin/env bash
# Static image checks. Boot and application testing are separate.
set -euo pipefail

fail() { echo "ERROR: $*" >&2; exit 1; }
require_file() { [[ -f "$1" && -s "$1" ]] || fail "Missing or empty file: $1"; }

check_tree() {
    local root=$1 pair kernel initrd
    require_file "$root/isolinux/isolinux.bin"
    require_file "$root/EFI/BOOT/BOOTX64.EFI"
    require_file "$root/LiveOS/squashfs.img"
    for pair in "images/pxeboot/vmlinuz images/pxeboot/initrd.img" \
                "isolinux/vmlinuz0 isolinux/initrd0.img" \
                "isolinux/vmlinuz isolinux/initrd.img"; do
        read -r kernel initrd <<< "$pair"
        if [[ -f "$root/$kernel" && -s "$root/$kernel" && -f "$root/$initrd" && -s "$root/$initrd" ]]; then
            echo "Found BIOS, UEFI, live filesystem and boot pair: $kernel + $initrd"
            return 0
        fi
    done
    find "$root" -maxdepth 4 -type f \( -iname '*vmlinuz*' -o -iname '*initrd*' \) -print >&2
    fail "No complete kernel and initrd pair"
}

check_digest() {
    local iso=$1 manifest=$2 expected actual
    require_file "$manifest"
    expected=$(awk -v file="$(basename "$iso")" '$2 == file || $2 == "*" file || $2 == "./" file {print $1}' "$manifest")
    [[ $expected =~ ^[[:xdigit:]]{64}$ ]] || fail "Expected exactly one checksum for $iso"
    actual=$(sha256sum -- "$iso")
    [[ ${actual%% *} == "${expected,,}" ]] || fail "SHA256 mismatch for $iso"
    echo "Checksum matches $manifest"
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    iso=${1:?Usage: comprehensive-test.sh image.iso [checksum-file]}
    require_file "$iso"
    manifest=${2:-$(dirname "$iso")/SHA256SUMS}
    if [[ $# -gt 1 || -f "$manifest" ]]; then
        check_digest "$iso" "$manifest"
    else
        echo "No checksum file supplied. Digest verification skipped."
    fi
    root=$(mktemp -d)
    trap 'rmdir "$root"' EXIT
    sudo mount -o loop,ro,nosuid,nodev,noexec "$iso" "$root"
    trap 'sudo umount "$root" && rmdir "$root"' EXIT
    check_tree "$root"
fi
