#!/bin/bash
# Build the Fedora-Pop remix ISO INSIDE a Fedora 45 container.
# Run from the host (Pop!_OS) — needs podman, no host root required.
#
#   ./scripts/build-in-fedora.sh [gnome|kde|cinnamon|lts]
#
# Include the gated test installer only for test runs:
#   FEDORA_POP_INCLUDE_TEST_AUTOINSTALL=1 ./scripts/build-in-fedora.sh gnome
#
# Output: build/Fedora-Pop-45-{GNOME|KDE|Cinnamon|LTS}.iso
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$HERE"

VARIANT="${1:-gnome}"
case "$VARIANT" in
    gnome)
        KICKSTART="kickstart/fedora-pop.ks"
        OUT="build/Fedora-Pop-45-GNOME.iso"
        LABEL="Fedora-Pop-45-GNOME"
        ;;
    kde)
        KICKSTART="kickstart/fedora-pop-kde.ks"
        OUT="build/Fedora-Pop-45-KDE.iso"
        LABEL="Fedora-Pop-45-KDE"
        ;;
    cinnamon)
        KICKSTART="kickstart/fedora-pop-cinnamon.ks"
        OUT="build/Fedora-Pop-45-Cinnamon.iso"
        LABEL="Fedora-Pop-45-Cinnamon"
        ;;
    lts)
        KICKSTART="kickstart/fedora-pop-lts.ks"
        OUT="build/Fedora-Pop-45-LTS.iso"
        LABEL="Fedora-Pop-45-LTS"
        ;;
    *)
        echo "Usage: $0 [gnome|kde|cinnamon|lts]"
        exit 1
        ;;
esac

IMAGE="${FEDORA_IMAGE:-registry.fedoraproject.org/fedora:45}"
INCLUDE_TEST_AUTOINSTALL="${FEDORA_POP_INCLUDE_TEST_AUTOINSTALL:-0}"
if [[ "$INCLUDE_TEST_AUTOINSTALL" != 0 && "$INCLUDE_TEST_AUTOINSTALL" != 1 ]]; then
    echo "FEDORA_POP_INCLUDE_TEST_AUTOINSTALL must be 0 or 1" >&2
    exit 1
fi
mkdir -p build

echo ">> Variant        : $VARIANT"
echo ">> Kickstart      : $KICKSTART"
echo ">> Container image : $IMAGE"
echo ">> Output ISO     : $OUT"
echo ">> Test installer : $INCLUDE_TEST_AUTOINSTALL"

podman run --rm --privileged \
  --device /dev/loop-control \
  -e "FEDORA_POP_INCLUDE_TEST_AUTOINSTALL=$INCLUDE_TEST_AUTOINSTALL" \
  -v "$HERE":/work:Z \
  -w /work \
  "$IMAGE" \
  bash -lc '
    set -eux

    # livecd-creator needs loop devices for the ext3 filesystem image.
    [ -e /dev/loop-control ] || mknod -m 0600 /dev/loop-control c 10 237 || true
    for i in $(seq 0 15); do
        [ -e "/dev/loop$i" ] || mknod -m 0660 "/dev/loop$i" b 7 "$i" || true
    done

    # Toolchain: livecd-creator consumes the kickstart and emits a live ISO.
    dnf install -y \
        livecd-tools \
        lorax lorax-templates-generic \
        syslinux grub2-efi-x64 grub2-efi-x64-cdboot shim-x64 \
        xorriso rsync squashfs-tools \
        anaconda-live anaconda dracut-live \
        glibc-langpack-en distribution-gpg-keys

    # Workaround for livecd-tools issue #258: os.path.ismount() cannot detect
    # bind mounts on the same filesystem, so /sys/fs/selinux and the dnf cache
    # are never unmounted -> "leaked a reference" error. Patch it to use
    # `mountpoint`, which detects bind mounts correctly.
    python3 /work/scripts/patch-imgcreate.py
    python3 /work/scripts/patch-rpm-trust.py

    # The fresh installroot has no RPM signing keys, so the transaction check
    # fails with NOKEY. Import Fedora and RPM Fusion keys without disabling
    # signature checking.

    # The kickstart applies the overlay from /run/install/repo/overlay.
    # livecd-creator bind-mounts the build repo there during %post.
    mkdir -p /run/install/repo
    bash /work/scripts/prepare-build-overlay.sh \
        /work/overlay \
        /run/install/repo/overlay \
        "$FEDORA_POP_INCLUDE_TEST_AUTOINSTALL"

    # Keep the image builder temporary files on the workspace filesystem,
    # rather than the container writable layer. Record both bytes and inodes.
    mkdir -p /work/build/tmp
    df -h /work/build/tmp /var/tmp
    df -i /work/build/tmp /var/tmp
    cd /work/build
    livecd-creator \
        --tmpdir=/work/build/tmp \
        --config=/work/'"$KICKSTART"' \
        --fslabel='"$LABEL"' \
        --flat-squashfs \
        --cache=/work/build/cache || {
            status=$?
            echo "ISO creation failed; filesystem capacity at failure:" >&2
            df -h || true
            df -i || true
            exit "$status"
        }

    echo ">> Build complete"
  '

echo ">> Done. ISO at: $OUT"
