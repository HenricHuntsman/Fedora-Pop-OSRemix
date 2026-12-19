#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source tests/comprehensive-test.sh
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
cd "$fixture"
mkdir -p isolinux EFI/BOOT LiveOS images/pxeboot
for f in isolinux/isolinux.bin EFI/BOOT/BOOTX64.EFI LiveOS/squashfs.img; do echo ok > "$f"; done
reject() {
    if ( "$@" ) 2>/dev/null; then echo "Unexpected success: $*" >&2; exit 1; fi
}
reject check_tree .
echo kernel > isolinux/vmlinuz0
echo initrd > images/pxeboot/initrd.img
reject check_tree .
echo initrd > isolinux/initrd0.img
check_tree .
: > isolinux/initrd0.img
reject check_tree .
echo kernel > images/pxeboot/vmlinuz
check_tree .
rm LiveOS/squashfs.img
reject check_tree .
echo contents > image.iso
sha256sum image.iso > sums
check_digest image.iso sums
echo changed >> image.iso
reject check_digest image.iso sums
sha256sum image.iso image.iso > sums
reject check_digest image.iso sums
echo "ISO layout and checksum regression tests passed"
