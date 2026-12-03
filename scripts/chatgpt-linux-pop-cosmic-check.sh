#!/bin/bash
# chatgpt-linux-pop-cosmic-check.sh
#
# READ-ONLY compatibility check for the upstream "ChatGPT desktop app for Linux"
# (preview) on Pop!_OS COSMIC ("Cosmic Pop"). Installs nothing, changes nothing,
# sends nothing anywhere. Prints facts + recommended next steps.
#
# Upstream app: https://learn.chatgpt.com/docs/linux/linux-app
#   - formally supports Ubuntu 24.04/26.04, Debian 13, Fedora 43/44, Arch (x64+ARM64)
#   - Pop!_OS COSMIC is NOT in that list ("other distros may work, not formally supported")
#   - apt route on Pop!_OS COSMIC = Ubuntu/Debian .deb (Pop!_OS ID=pop, ID_LIKE ubuntu/debian)
#   - Wayland: native experimental; XWayland used when available; `--ozone-platform=wayland`
#   - known COSMIC+Wayland+NVIDIA screenshot-paste freeze: openai/codex#59193
#
# Env overrides (for testing): OS_RELEASE=/path/to/os-release
set -euo pipefail

OS_RELEASE="${OS_RELEASE:-/etc/os-release}"

warns=0
fails=0
note() { printf '%s\n' "$*"; }
warn() { printf 'WARN  %s\n' "$*"; warns=$((warns + 1)); }
fail() { printf 'FAIL  %s\n' "$*"; fails=$((fails + 1)); }
ok()   { printf 'OK    %s\n' "$*"; }

# ---- os-release ------------------------------------------------------------
os_NAME=""; os_ID=""; os_ID_LIKE=""; os_VERSION_ID=""; os_VERSION_CODENAME=""; os_UBUNTU_CODENAME=""
if [ -r "$OS_RELEASE" ]; then
    # shellcheck disable=SC1090
    . "$OS_RELEASE"
    os_NAME="${NAME:-}"; os_ID="${ID:-}"; os_ID_LIKE="${ID_LIKE:-}"
    os_VERSION_ID="${VERSION_ID:-}"; os_VERSION_CODENAME="${VERSION_CODENAME:-}"
    os_UBUNTU_CODENAME="${UBUNTU_CODENAME:-}"
else
    fail "cannot read $OS_RELEASE"
fi

note "== ChatGPT Linux app on Pop!_OS COSMIC — read-only check =="
note ""

# ---- platform --------------------------------------------------------------
note "-- platform --"
note "os-release : $OS_RELEASE"
note "NAME       : ${os_NAME:-?}"
note "ID         : ${os_ID:-?}"
note "ID_LIKE    : ${os_ID_LIKE:-?}"
note "VERSION_ID : ${os_VERSION_ID:-?}"
note "CODENAME   : ${os_VERSION_CODENAME:-?}${os_UBUNTU_CODENAME:+ (ubuntu=$os_UBUNTU_CODENAME)}"

arch="$(uname -m 2>/dev/null || echo unknown)"
case "$arch" in
    x86_64|amd64)        deb_arch="amd64";  pkg="chatgpt_amd64.deb" ;;
    aarch64|arm64)       deb_arch="arm64";  pkg="chatgpt_arm64.deb" ;;
    *)                   deb_arch="";        pkg="" ;;
esac
note "uname -m   : $arch"
if [ -n "$deb_arch" ]; then
    ok "arch supported upstream: x64/ARM64 -> Ubuntu/Debian .deb '$pkg'"
else
    fail "arch '$arch' has no upstream ChatGPT Linux package (need x86_64 or aarch64/arm64)"
fi

# ---- Pop!_OS COSMIC detection ---------------------------------------------
note ""
note "-- Pop!_OS COSMIC --"
is_pop=0; is_cosmic=0
[ "$os_ID" = "pop" ] && is_pop=1
desktop="${XDG_CURRENT_DESKTOP:-}"
if printf '%s' "$desktop" | grep -qi cosmic; then is_cosmic=1; fi
if command -v cosmic-comp >/dev/null 2>&1; then is_cosmic=1; fi
if [ -e /usr/share/wayland-sessions/cosmic.desktop ]; then is_cosmic=1; fi

if [ "$is_pop" -eq 1 ]; then ok "Pop!_OS detected (ID=pop)"; else warn "not Pop!_OS (ID=${os_ID:-?}); target is Pop!_OS COSMIC"; fi
if [ "$is_cosmic" -eq 1 ]; then ok "COSMIC desktop detected (XDG_CURRENT_DESKTOP=${desktop:-?})"; else warn "COSMIC not detected in this session (XDG_CURRENT_DESKTOP=${desktop:-unset})"; fi

if [ "$is_pop" -eq 1 ] && [ "$is_cosmic" -eq 1 ]; then
    note "-> Pop!_OS COSMIC. Upstream does NOT formally support it; apt + Ubuntu/Debian .deb is the expected route."
fi

# ---- session / Wayland / XWayland -----------------------------------------
note ""
note "-- session / display --"
note "XDG_SESSION_TYPE   : ${XDG_SESSION_TYPE:-unset}"
note "XDG_CURRENT_DESKTOP: ${XDG_CURRENT_DESKTOP:-unset}"
note "WAYLAND_DISPLAY    : ${WAYLAND_DISPLAY:-unset}"
note "DISPLAY            : ${DISPLAY:-unset}"
if command -v Xwayland >/dev/null 2>&1; then
    ok "XWayland present ($(command -v Xwayland)) -> app can use X11/XWayland in a Wayland session"
else
    warn "XWayland not found -> native Wayland required; upstream native Wayland is experimental"
fi
if [ "${XDG_SESSION_TYPE:-}" = "wayland" ]; then
    note "-> Wayland session: app uses XWayland when available; native Wayland via chatgpt --ozone-platform=wayland (experimental)"
fi

# ---- package manager -------------------------------------------------------
note ""
note "-- package manager --"
if command -v apt >/dev/null 2>&1 && command -v dpkg >/dev/null 2>&1; then
    ok "apt + dpkg present (Pop!_OS COSMIC apt route)"
else
    fail "apt/dpkg not found -> Ubuntu/Debian .deb route may not apply here"
fi

# ---- GPU / NVIDIA ----------------------------------------------------------
note ""
note "-- GPU / NVIDIA --"
if command -v nvidia-smi >/dev/null 2>&1; then
    gpu="$(nvidia-smi --query-gpu=name,driver_version --format=csv,noheader 2>/dev/null | head -1 || true)"
    ok "NVIDIA proprietary driver: ${gpu:-present}"
    note "-> COSMIC+Wayland+NVIDIA screenshot-paste freeze risk: openai/codex#59193"
    note "   workaround if pasting a screenshot hangs:"
    note "   /usr/lib/chatgpt/ChatGPT --ozone-platform=wayland --enable-features=WaylandWindowDecorations --disable-gpu"
elif [ -e /sys/module/nvidia ] || [ -e /sys/module/nvidia_drm ]; then
    warn "NVIDIA kernel module present but nvidia-smi unavailable"
    note "-> COSMIC+Wayland+NVIDIA screenshot-paste freeze risk: openai/codex#59193 (see docs)"
else
    ok "no NVIDIA proprietary driver detected"
fi

# ---- ChatGPT installed? ----------------------------------------------------
note ""
note "-- ChatGPT Linux app --"
if command -v chatgpt >/dev/null 2>&1; then
    ok "chatgpt on PATH: $(command -v chatgpt)"
elif [ -x /usr/lib/chatgpt/ChatGPT ]; then
    ok "app binary present: /usr/lib/chatgpt/ChatGPT"
else
    note "chatgpt not installed"
fi
if command -v dpkg-query >/dev/null 2>&1; then
    ver="$(dpkg-query -W -f='${Version}' chatgpt 2>/dev/null || true)"
    [ -n "$ver" ] && note "dpkg package chatgpt version: $ver"
fi

# ---- recommendation --------------------------------------------------------
note ""
note "-- recommended --"
if [ -n "$pkg" ]; then
    note "package : Ubuntu/Debian .deb  $pkg"
    note "url     : https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/$pkg"
    note "install : sudo apt install ./$pkg        (download from https://learn.chatgpt.com/docs/linux/linux-app)"
    note "helper  : scripts/install-chatgpt-linux-pop-cosmic.sh [--install]"
    note "update  : sudo apt update && sudo apt install --only-upgrade chatgpt"
fi
note "launch  : chatgpt                                  (default; XWayland on COSMIC when available)"
note "native  : chatgpt --ozone-platform=wayland          (experimental; fully quit first)"
note "nvidia  : /usr/lib/chatgpt/ChatGPT --ozone-platform=wayland --enable-features=WaylandWindowDecorations --disable-gpu"
note "docs    : docs/CHATGPT-LINUX-POP-COSMIC-COMPATIBILITY.md"

# ---- caveats ---------------------------------------------------------------
note ""
note "-- caveats --"
note "* Pop!_OS COSMIC is NOT in upstream's official supported-distro list; app not verified here."
note "* Native Wayland experimental; floating windows/positioning/focus/shortcuts may not fully work."
note "* Computer Use is not available in the Linux preview."
note "* COSMIC+Wayland+NVIDIA screenshot-paste freeze: openai/codex#59193 (workaround above)."

# ---- summary ---------------------------------------------------------------
note ""
note "== summary: $warns warning(s), $fails blocker(s) =="
[ "$fails" -eq 0 ]
