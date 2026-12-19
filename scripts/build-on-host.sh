#!/bin/bash
# Host-side entry point (run on Pop!_OS).
# livecd-creator needs loop devices, which rootless podman cannot allocate,
# so the container build runs rootful (sudo podman).
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VARIANT="${1:-gnome}"

# Keep the output directory under the invoking user's control. The container
# writes the ISO as root, but Make and CI write the manifests as this user.
output="$HERE/build"
mkdir -p -- "$output"
if [[ ! -w "$output" || ! -x "$output" ]]; then
    echo "Cannot write checksums in $output. Check directory ownership before rebuilding." >&2
    exit 1
fi

if ! command -v podman >/dev/null 2>&1; then
    echo "podman not found. Installing..."
    sudo apt-get update
    sudo apt-get install -y podman
fi

# Prefer rootful podman (loop devices required by livecd-creator).
if [ "$(id -u)" -ne 0 ]; then
    exec sudo -E "$HERE/scripts/build-in-fedora.sh" "$VARIANT"
else
    exec "$HERE/scripts/build-in-fedora.sh" "$VARIANT"
fi
