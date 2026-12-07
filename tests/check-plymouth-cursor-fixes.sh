#!/usr/bin/env bash
# Regression guard for the DragonPlymouth Alpha 001 hotfix set.
# Additive: does not modify check-install-fixes.sh. Fails if any of the
# plymouth / cursor-theme / flatpak-theme invariants regress:
#   1. the build kickstart selects the RPM-conflict-free `fedora-pop` plymouth
#      theme, and does so BEFORE dracut so it is baked into the initramfs.
#   2. the `fedora-pop` plymouth descriptor is a valid two-step theme whose
#      ImageDir and required images exist in the overlay.
#   3. the cursor theme is uniformly `Fedora-Pop-cursors` (no bare `Fedora-Pop`
#      cursor references left behind) and ships an index.theme.
#   4. the dconf user profile actually loads the fedora-pop system db.
#   5. the flatpak theming helper applies Fedora-Pop (not Adwaita).
set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KS="$HERE/kickstart/fedora-pop.ks"
PLYMOUTH_DESC="$HERE/overlay/usr/share/plymouth/themes/fedora-pop/fedora-pop.plymouth"
PLYMOUTH_DIR="$HERE/overlay/usr/share/plymouth/themes/fedora-pop"
CURSOR_DIR="$HERE/overlay/usr/share/icons/Fedora-Pop-cursors"
DCONF_PROFILE="$HERE/overlay/etc/dconf/profile/user"
FLATPAK="$HERE/overlay/usr/bin/fedora-pop-flatpak"
rc=0
fail() { echo "[FAIL] $*"; rc=1; }
ok()   { echo "[ OK ] $*"; }

# 1. kickstart selects the fedora-pop plymouth theme ...
if grep -Eq '^[[:space:]]*Theme=fedora-pop[[:space:]]*$' "$KS" 2>/dev/null; then
    ok "kickstart selects plymouth Theme=fedora-pop"
else
    fail "kickstart does not set plymouth Theme=fedora-pop"
fi
# ... and writes it before dracut so the theme lands in the initramfs.
theme_line=$(grep -nE '^[[:space:]]*Theme=fedora-pop[[:space:]]*$' "$KS" 2>/dev/null | head -1 | cut -d: -f1)
dracut_line=$(grep -nE 'dracut -f' "$KS" 2>/dev/null | head -1 | cut -d: -f1)
if [ -n "$theme_line" ] && [ -n "$dracut_line" ] && [ "$theme_line" -lt "$dracut_line" ]; then
    ok "plymouthd.conf (Theme=fedora-pop) is written before dracut"
else
    fail "plymouth theme selection is not ordered before dracut (theme_line=${theme_line:-?} dracut_line=${dracut_line:-?})"
fi

# 2. plymouth descriptor is a valid two-step theme with existing assets.
if [ -f "$PLYMOUTH_DESC" ]; then
    ok "fedora-pop.plymouth descriptor present"
    if grep -q 'ModuleName=two-step' "$PLYMOUTH_DESC" 2>/dev/null; then
        ok "fedora-pop.plymouth uses the two-step plugin"
    else
        fail "fedora-pop.plymouth is not a two-step theme"
    fi
    if grep -Eq '^ImageDir=/usr/share/plymouth/themes/fedora-pop[[:space:]]*$' "$PLYMOUTH_DESC" 2>/dev/null; then
        ok "fedora-pop.plymouth ImageDir points at the overlay theme dir"
    else
        fail "fedora-pop.plymouth ImageDir is wrong or missing"
    fi
    missing=0
    for img in watermark.png entry.png keyboard.png lock.png capslock.png bullet.png; do
        [ -f "$PLYMOUTH_DIR/$img" ] || { fail "plymouth theme missing $img"; missing=1; }
    done
    ls "$PLYMOUTH_DIR"/animation-*.png >/dev/null 2>&1 || { fail "plymouth theme has no animation frames"; missing=1; }
    ls "$PLYMOUTH_DIR"/throbber-*.png  >/dev/null 2>&1 || { fail "plymouth theme has no throbber frames"; missing=1; }
    [ "$missing" -eq 0 ] && ok "fedora-pop plymouth theme ships all required images"
else
    fail "fedora-pop.plymouth descriptor is missing"
fi

# 3. cursor theme is uniformly Fedora-Pop-cursors.
if grep -rEq "cursor-theme[[:space:]]*=?[[:space:]]*['\"]?Fedora-Pop['\"]?[[:space:]]*$" "$HERE/overlay" 2>/dev/null; then
    fail "a bare 'Fedora-Pop' cursor-theme reference remains (should be Fedora-Pop-cursors)"
else
    ok "no bare 'Fedora-Pop' cursor-theme references remain"
fi
if [ -f "$CURSOR_DIR/index.theme" ]; then
    ok "Fedora-Pop-cursors ships an index.theme"
else
    fail "Fedora-Pop-cursors is missing index.theme"
fi

# 4. dconf user profile loads the fedora-pop system db.
if grep -Eq '^system-db:fedora-pop[[:space:]]*$' "$DCONF_PROFILE" 2>/dev/null; then
    ok "dconf user profile loads system-db:fedora-pop"
else
    fail "dconf user profile does not load system-db:fedora-pop"
fi

# 5. flatpak theming helper applies Fedora-Pop, not Adwaita.
if grep -Eq '^THEME_NAME="Fedora-Pop"$' "$FLATPAK" 2>/dev/null \
   && grep -Eq '^ICON_THEME="Fedora-Pop"$' "$FLATPAK" 2>/dev/null; then
    ok "fedora-pop-flatpak applies the Fedora-Pop theme"
else
    fail "fedora-pop-flatpak does not apply the Fedora-Pop theme"
fi

# 6. cross-check both shipped themes with the static doctor (if available).
#    This is a static parse only; it never runs plymouthd or touches the host
#    boot chain. Skipped (not failed) when python3 is unavailable.
DOCTOR="$HERE/scripts/plymouth-doctor.py"
if command -v python3 >/dev/null 2>&1 && [ -f "$DOCTOR" ]; then
    if python3 "$DOCTOR" --root "$HERE/overlay" \
        "$HERE/overlay/usr/share/plymouth/themes/fedora-pop" \
        "$HERE/overlay/usr/share/plymouth/themes/charge" >/dev/null 2>&1; then
        ok "plymouth-doctor validates fedora-pop + charge themes"
    else
        fail "plymouth-doctor rejected a shipped plymouth theme"
    fi
else
    echo "[SKIP] plymouth-doctor (python3 or script not available)"
fi

# 7. The desktop editions must request a real boot kernel explicitly.
for variant in fedora-pop fedora-pop-kde fedora-pop-cinnamon; do
    ks="$HERE/kickstart/$variant.ks"
    for pkg in kernel kernel-core kernel-modules-core kernel-modules; do
        grep -Fxq "$pkg" "$ks" || fail "$variant missing $pkg"
    done
    grep -Fq 'Missing bootable kernel in live installroot' "$ks" || fail "$variant missing kernel guard"
done
cinnamon="$HERE/kickstart/fedora-pop-cinnamon.ks"
for pkg in lightdm lightdm-gtk xorg-x11-server-Xorg; do
    grep -Fxq "$pkg" "$cinnamon" || fail "Cinnamon missing $pkg"
done
grep -Fxq 'mkdir -p /etc/lightdm/lightdm.conf.d' "$cinnamon" || fail "Cinnamon LightDM configuration directory is not created"

if [ "$rc" -eq 0 ]; then
    echo "RESULT: PASS"
else
    echo "RESULT: FAIL"
fi
exit "$rc"