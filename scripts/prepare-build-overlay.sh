#!/usr/bin/env bash
set -euo pipefail

source_dir="${1:?Usage: prepare-build-overlay.sh SOURCE DESTINATION [INCLUDE_TEST_AUTOINSTALL]}"
destination="${2:?Usage: prepare-build-overlay.sh SOURCE DESTINATION [INCLUDE_TEST_AUTOINSTALL]}"
include_test_autoinstall="${3:-0}"

if [[ "$include_test_autoinstall" != 0 && "$include_test_autoinstall" != 1 ]]; then
    echo "INCLUDE_TEST_AUTOINSTALL must be 0 or 1" >&2
    exit 1
fi

test_installer_paths=(
    usr/bin/fedora-pop-autoinstall
    usr/share/fedora-pop/install.ks
    etc/systemd/system/fedora-pop-autoinstall.service
    etc/skel/.config/autostart/fedora-pop-autoinstall.desktop
)

cp -a "$source_dir" "$destination"

if [[ "$include_test_autoinstall" == 0 ]]; then
    for path in "${test_installer_paths[@]}"; do
        rm -f "$destination/$path"
        if [[ -e "$destination/$path" ]]; then
            echo "Refusing production ISO build with test installer file: $path" >&2
            exit 1
        fi
    done
fi
