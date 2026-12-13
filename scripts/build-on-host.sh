#!/bin/bash
# Host-side entry point (run on Pop!_OS).
# livecd-creator needs loop devices, which rootless podman cannot allocate,
# so the container build runs rootful (sudo podman).
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VARIANT="${1:-gnome}"

if ! command -v podman >/dev/null 2>&1; then
    echo "podman not found. Installing..."
    sudo apt-get update
    sudo apt-get install -y podman
fi

# Create the output directory as the caller so the checksum step can write to it.
mkdir -p "$HERE/build"

# Prefer rootful podman (loop devices required by livecd-creator).
if [ "$(id -u)" -ne 0 ]; then
    exec sudo -E "$HERE/scripts/build-in-fedora.sh" "$VARIANT"
else
    exec "$HERE/scripts/build-in-fedora.sh" "$VARIANT"
fi