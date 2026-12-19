#!/usr/bin/env bash
# Exercise the real Make targets without invoking sudo or downloading packages.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'chmod u+w "$tmp"/case*/build 2>/dev/null || true; rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
export PATH="$tmp/bin:$PATH"
# Always take the unprivileged branch, even in a root-owned test container.
cat > "$tmp/bin/id" <<'EOF'
#!/bin/bash
[[ $1 == -u ]] || exit 1
echo 1000
EOF
cat > "$tmp/bin/sudo" <<'EOF'
#!/bin/bash
set -eu
[[ $1 == -E && $2 == "$PWD/scripts/build-in-fedora.sh" ]]
[[ -d build && -w build ]] || { echo "Missing user-writable build directory" >&2; exit 1; }
case "$3" in
    cinnamon) desktop=Cinnamon ;;
    gnome|kde|lts) desktop=${3^^} ;;
    *) exit 1 ;;
esac
printf 'fixture %s\n' "$3" > "build/Fedora-Pop-45-$desktop.iso"
EOF
printf '#!/bin/bash\nexit 1\n' > "$tmp/bin/podman"
chmod +x "$tmp/bin/"*
for variant in gnome kde cinnamon lts; do
    work="$tmp/case $variant"
    mkdir -p "$work/scripts"
    cp "$repo/Makefile" "$work/"
    cp "$repo/scripts/build-on-host.sh" "$work/scripts/"
    make -C "$work" "$variant"
    (
        cd "$work/build"
        sha256sum ./*.iso > "SHA256SUMS.$variant"
        sha256sum -c "SHA256SUMS.$variant"
    )
done
if (( EUID != 0 )); then
    chmod 0555 "$work/build"
    if make -C "$work" lts > "$tmp/log" 2>&1; then
        echo "Expected a read-only output directory to stop the build" >&2
        exit 1
    fi
    grep -Fq 'Cannot write checksums' "$tmp/log"
fi
echo "Build output regression tests passed"
