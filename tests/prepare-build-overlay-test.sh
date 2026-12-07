#!/usr/bin/env bash
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

SOURCE="$TMPDIR/source"
mkdir -p "$SOURCE"
for path in \
    usr/bin/fedora-pop-autoinstall \
    usr/share/fedora-pop/install.ks \
    etc/systemd/system/fedora-pop-autoinstall.service \
    etc/skel/.config/autostart/fedora-pop-autoinstall.desktop; do
    mkdir -p "$SOURCE/$(dirname "$path")"
    touch "$SOURCE/$path"
done

bash "$HERE/scripts/prepare-build-overlay.sh" "$SOURCE" "$TMPDIR/production"
for path in \
    usr/bin/fedora-pop-autoinstall \
    usr/share/fedora-pop/install.ks \
    etc/systemd/system/fedora-pop-autoinstall.service \
    etc/skel/.config/autostart/fedora-pop-autoinstall.desktop; do
    test ! -e "$TMPDIR/production/$path"
done

bash "$HERE/scripts/prepare-build-overlay.sh" "$SOURCE" "$TMPDIR/test" 1
for path in \
    usr/bin/fedora-pop-autoinstall \
    usr/share/fedora-pop/install.ks \
    etc/systemd/system/fedora-pop-autoinstall.service \
    etc/skel/.config/autostart/fedora-pop-autoinstall.desktop; do
    test -f "$TMPDIR/test/$path"
done

if bash "$HERE/scripts/prepare-build-overlay.sh" "$SOURCE" "$TMPDIR/invalid" yes; then
    echo "Invalid test-installer mode was accepted" >&2
    exit 1
fi

echo "Production/test overlay checks passed"

# Integration guard: the source actually consumed by the ISO builder must be
# the filtered staging directory, not the original repository overlay.
grep -Fq '("/run/install/repo/overlay", "/mnt/fedora-pop-overlay")' "$HERE/scripts/patch-imgcreate.py"
if grep -Fq '("/work/overlay", "/mnt/fedora-pop-overlay")' "$HERE/scripts/patch-imgcreate.py"; then
    echo "Unfiltered overlay bind mount found" >&2
    exit 1
fi
for variant in fedora-pop fedora-pop-kde fedora-pop-cinnamon; do
    ks="$HERE/kickstart/$variant.ks"
    grep -Fxq 'OVERLAY=/mnt/fedora-pop-overlay' "$ks"
    if grep -Fq 'for c in /mnt/fedora-pop-overlay' "$ks"; then
        echo "Unsafe overlay fallback found in $ks" >&2
        exit 1
    fi
done
echo "Prepared overlay integration guard passed"
