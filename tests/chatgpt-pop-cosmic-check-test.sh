#!/bin/bash
# Offline test for scripts/chatgpt-linux-pop-cosmic-check.sh
# Uses a fixture os-release (Pop!_OS COSMIC 26.04) + OS_RELEASE override.
# Read-only w.r.t. the system; writes only a temp fixture.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHECK="$HERE/scripts/chatgpt-linux-pop-cosmic-check.sh"

TMP="${TMPDIR:-/tmp/opencode}"
mkdir -p "$TMP"
FIX="$TMP/pop-cosmic-os-release.fixture"
trap 'rm -f "$FIX"' EXIT

cat > "$FIX" <<'EOF'
NAME="Pop!_OS"
VERSION="26.04 LTS"
ID=pop
ID_LIKE="ubuntu debian"
PRETTY_NAME="Pop!_OS 26.04 LTS"
VERSION_ID="26.04"
VERSION_CODENAME=resolute
UBUNTU_CODENAME=resolute
EOF

fail() { echo "TEST FAIL: $*" >&2; exit 1; }

# 1) syntax
bash -n "$CHECK" || fail "bash -n failed"

# 2) runs read-only against fixture; must exit 0 (no blockers on a normal pop+cosmic host)
out="$(OS_RELEASE="$FIX" XDG_CURRENT_DESKTOP=COSMIC XDG_SESSION_TYPE=wayland WAYLAND_DISPLAY=wayland-1 "$CHECK")" \
    || fail "checker exited non-zero on pop-cosmic fixture"

# 3) key assertions
printf '%s' "$out" | grep -q 'ID         : pop'                || fail "did not detect ID=pop"
printf '%s' "$out" | grep -qi 'Pop!_OS COSMIC'                 || fail "did not report Pop!_OS COSMIC"
printf '%s' "$out" | grep -q 'chatgpt_amd64.deb\|chatgpt_arm64.deb' || fail "no .deb package recommendation"
printf '%s' "$out" | grep -q 'ozone-platform=wayland'          || fail "no Wayland recommendation"
printf '%s' "$out" | grep -q 'not in upstream'                 || { printf '%s' "$out" | grep -qi 'NOT in upstream\|NOT formally supported' || fail "missing not-formally-supported caveat"; }
printf '%s' "$out" | grep -q '59193'                           || fail "missing openai/codex#59193 reference"
printf '%s' "$out" | grep -qi 'Computer Use'                   || fail "missing Computer Use limitation"

# 4) unsupported arch -> blocker (exit 1). We can't fake uname; emulate via a stub PATH.
STUB="$TMP/stubbin"; mkdir -p "$STUB"
printf '#!/bin/sh\necho riscv64\n' > "$STUB/uname"; chmod +x "$STUB/uname"
if OS_RELEASE="$FIX" PATH="$STUB:$PATH" "$CHECK" >/dev/null 2>&1; then
    fail "unsupported arch should exit non-zero"
fi

# 5) install helper: dry-run is default and harmless
out="$("$HERE/scripts/install-chatgpt-linux-pop-cosmic.sh")" || fail "install helper dry-run failed"
printf '%s' "$out" | grep -q 'DRY RUN' || fail "install helper not dry-run by default"
printf '%s' "$out" | grep -q 'chatgpt_amd64.deb\|chatgpt_arm64.deb' || fail "install helper picked no .deb"
printf '%s' "$out" | grep -q 'persistent.oaistatic.com/codex-app-prod/linux/deb/latest' || fail "install helper wrong source URL"
bash -n "$HERE/scripts/install-chatgpt-linux-pop-cosmic.sh" || fail "install helper bash -n failed"

echo "PASS: chatgpt-pop-cosmic-check-test"
