#!/bin/bash
# install-chatgpt-linux-pop-cosmic.sh
#
# Install the upstream "ChatGPT desktop app for Linux" (preview) on Pop!_OS COSMIC
# via the Ubuntu/Debian .deb + apt route. Official app docs:
#   https://learn.chatgpt.com/docs/linux/linux-app
#
# Pop!_OS COSMIC is NOT in upstream's formally-supported list ("may work, not formally
# supported"). This helper only wires up the correct package; it cannot add official
# support, and the app is not verified here.
#
# SAFETY:
#   * DRY RUN by default. Pass --install to actually download + `sudo apt install`.
#   * Only ever installs ONE local .deb; never runs `apt update`/`apt upgrade`.
#   * Downloads only over HTTPS from the official host (persistent.oaistatic.com),
#     the exact URL published on the official docs page.
#   * Uses a temp dir; nothing is left behind.
#
# Usage:
#   scripts/install-chatgpt-linux-pop-cosmic.sh            # dry run
#   scripts/install-chatgpt-linux-pop-cosmic.sh --install  # download + apt install (sudo)
#   scripts/install-chatgpt-linux-pop-cosmic.sh --arch arm64 --install
set -euo pipefail

DO_INSTALL=0
ARCH=""
DEB_BASE="https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest"

while [ $# -gt 0 ]; do
    case "$1" in
        --install) DO_INSTALL=1 ;;
        --arch) ARCH="${2:-}"; shift ;;
        --arch=*) ARCH="${1#*=}" ;;
        -h|--help)
            sed -n '2,24p' "$0"; exit 0 ;;
        *) echo "unknown argument: $1" >&2; exit 2 ;;
    esac
    shift
done

die() { echo "ERROR: $*" >&2; exit 1; }

# ---- preflight -------------------------------------------------------------
command -v apt >/dev/null 2>&1 || die "apt not found; this helper targets Pop!_OS COSMIC (apt/dpkg)."
command -v dpkg >/dev/null 2>&1 || die "dpkg not found; this helper targets Pop!_OS COSMIC (apt/dpkg)."
if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
    die "need curl or wget to download the official .deb"
fi

if [ -z "$ARCH" ]; then
    m="$(uname -m)"
    case "$m" in
        x86_64|amd64)  ARCH="amd64" ;;
        aarch64|arm64) ARCH="arm64" ;;
        *) die "unsupported architecture '$m' (need x86_64 or aarch64/arm64)" ;;
    esac
fi
case "$ARCH" in
    amd64|arm64) : ;;
    *) die "unsupported --arch '$ARCH' (need amd64 or arm64)" ;;
esac

PKG="chatgpt_${ARCH}.deb"
URL="${DEB_BASE}/${PKG}"

# warn if not Pop!_OS COSMIC, but don't hard-block (upstream: not formally supported)
if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    if [ "${ID:-}" != "pop" ]; then
        echo "NOTE: ID=${ID:-?}, not Pop!_OS; this helper targets Pop!_OS COSMIC. Continuing (not formally supported)." >&2
    fi
fi

echo "ChatGPT Linux app — Pop!_OS COSMIC install (apt + Ubuntu/Debian .deb)"
echo "  arch      : $ARCH"
echo "  package   : $PKG"
echo "  source    : $URL   (official host; HTTPS)"
echo "  official  : https://learn.chatgpt.com/docs/linux/linux-app"
echo "  support   : Pop!_OS COSMIC NOT formally supported by upstream; verify after install."

if [ "$DO_INSTALL" -ne 1 ]; then
    cat <<EOF

DRY RUN — nothing downloaded, nothing installed. To proceed:

  re-run with --install, which will:
    tmp=\$(mktemp -d)
    curl -fL --proto '=https' --tlsv1.2 -o "\$tmp/$PKG" "$URL"
    sudo apt install "\$tmp/$PKG"        # apt will show what it will do; no apt upgrade
  or manually:
    cd ~/Downloads
    # download $PKG from https://learn.chatgpt.com/docs/linux/linux-app
    sudo apt install ./$PKG

Update later:  sudo apt update && sudo apt install --only-upgrade chatgpt
Check first :  scripts/chatgpt-linux-pop-cosmic-check.sh
EOF
    exit 0
fi

# ---- real install (only with --install) ------------------------------------
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading $PKG ..."
if command -v curl >/dev/null 2>&1; then
    curl -fL --proto '=https' --tlsv1.2 -o "$TMP/$PKG" "$URL"
else
    wget -q -O "$TMP/$PKG" "$URL"
fi

echo "Installing $TMP/$PKG via apt (sudo) ..."
sudo apt install "$TMP/$PKG"

cat <<EOF

Done. Next:
  * run 'chatgpt' and sign in with your ChatGPT account
  * update later: sudo apt update && sudo apt install --only-upgrade chatgpt
  * check    : scripts/chatgpt-linux-pop-cosmic-check.sh
  * docs     : docs/CHATGPT-LINUX-POP-COSMIC-COMPATIBILITY.md

If pasting a screenshot freezes on COSMIC + Wayland + NVIDIA (openai/codex#59193), try:
  /usr/lib/chatgpt/ChatGPT --ozone-platform=wayland --enable-features=WaylandWindowDecorations --disable-gpu
EOF
