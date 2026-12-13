#!/usr/bin/env bash
# Regression guard for the Alpha 002 installer fixes.
# Fails if the two confirmed Anaconda blockers reappear:
#   1. liveimg source must point at the real live mount (/run/initramfs/live),
#      not the non-existent /run/install/repo.
#   2. a 1 MiB biosboot partition must exist for BIOS+GPT installs.
# Also guards the fedora-pop-setup.service ordering-cycle fix.
set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KS="$HERE/overlay/usr/share/fedora-pop/install.ks"
SVC="$HERE/overlay/etc/systemd/system/fedora-pop-setup.service"
rc=0
fail() { echo "[FAIL] $*"; rc=1; }
ok()   { echo "[ OK ] $*"; }

# 1. liveimg source path
if grep -q 'liveimg --url=file:///run/initramfs/live/LiveOS/squashfs.img' "$KS" 2>/dev/null; then
    ok "liveimg points at /run/initramfs/live/LiveOS/squashfs.img"
else
    fail "liveimg source is not the verified live mount path"
fi
if grep -q '/run/install/repo/LiveOS/squashfs.img' "$KS" 2>/dev/null; then
    fail "liveimg still references the non-existent /run/install/repo path"
fi

# 2. biosboot partition
if grep -Eq '^part biosboot --fstype=biosboot --size=1 --ondisk=vda' "$KS" 2>/dev/null; then
    ok "biosboot partition present for BIOS+GPT"
else
    fail "missing 'part biosboot --fstype=biosboot --size=1 --ondisk=vda'"
fi

# 3. setup service ordering cycle
if grep -E '^[[:space:]]*After=.*graphical\.target' "$SVC" 2>/dev/null | grep -qv '^[[:space:]]*#'; then
    fail "fedora-pop-setup.service still orders After=graphical.target (ordering cycle)"
else
    ok "fedora-pop-setup.service has no graphical.target ordering cycle"
fi

# 4. normal authenticated serial login: the installed user must have a real
#    (non-locked) password so PAM serial-getty/ssh/sudo work.
if grep -Eq '^user --name=pop --groups=wheel --iscrypted --password=' "$KS" 2>/dev/null; then
    ok "install.ks sets a real (non-locked) password for pop (PAM login works)"
else
    fail "install.ks does not set a real password for pop (PAM serial login will fail)"
fi

# 5. the build kickstart must enable serial-getty@ttyS0 for headless access.
if grep -q 'serial-getty@ttyS0.service' "$HERE/kickstart/fedora-pop.ks" 2>/dev/null; then
    ok "kickstart enables serial-getty@ttyS0"
else
    fail "kickstart does not enable serial-getty@ttyS0"
fi

# 6. dedicated serial-login.service (PAM) must exist and be enabled, because the
#    stock serial-getty@.service does not spawn under the virtual hardware.
if [ -f "$HERE/overlay/etc/systemd/system/serial-login.service" ] \
   && grep -q 'serial-login.service' "$HERE/kickstart/fedora-pop.ks" 2>/dev/null; then
    ok "serial-login.service (PAM) present and enabled"
else
    fail "serial-login.service (PAM) missing or not enabled"
fi

# 7. serial-login must yield ttyS0 to the gated installer (no console conflict).
if grep -q 'ConditionKernelCommandLine=!fedora-pop.install=1' \
       "$HERE/overlay/etc/systemd/system/serial-login.service" 2>/dev/null \
   && grep -q 'Conflicts=serial-login.service' \
       "$HERE/overlay/etc/systemd/system/fedora-pop-autoinstall.service" 2>/dev/null; then
    ok "serial-login yields ttyS0 during fedora-pop.install=1"
else
    fail "serial-login does not yield ttyS0 to the autoinstaller (console conflict)"
fi

# 8. installed bootloaders must pin the serial console while keeping Plymouth.
for ks in "$HERE/kickstart/fedora-pop.ks" \
          "$HERE/kickstart/fedora-pop-kde.ks" \
          "$HERE/kickstart/fedora-pop-cinnamon.ks"; do
    if grep -Eq '^bootloader --append=.*console=ttyS0' "$ks" 2>/dev/null \
       && ! grep -q 'plymouth.enable=0' "$ks" 2>/dev/null; then
        ok "$(basename "$ks") pins console=ttyS0 with Plymouth enabled"
    else
        fail "$(basename "$ks") is missing console=ttyS0 or disables Plymouth"
    fi
done

# 9. Desktop Kickstarts must install a bootable kernel and validate it before
#    generating the live initramfs.
for ks in "$HERE/kickstart/fedora-pop.ks" \
          "$HERE/kickstart/fedora-pop-kde.ks" \
          "$HERE/kickstart/fedora-pop-cinnamon.ks"; do
    variant="$(basename "$ks" .ks)"
    if awk '
        /^%post --erroronfail/ { post = 1 }
        /^%end/ { post = 0 }
        post && $0 == "export PATH=/usr/sbin:/usr/bin:/sbin:/bin" { exported = 1 }
        post && /^if ! TMPDIR=.* dracut / { found = exported; exit }
        END { exit !found }
    ' "$ks"; then
        ok "$variant exports PATH before dracut"
    else
        fail "$variant needs an exported PATH before dracut"
    fi
    for package in kernel kernel-core kernel-modules-core kernel-modules; do
        if grep -Fxq "$package" "$ks" 2>/dev/null; then
            ok "$variant explicitly installs $package"
        else
            fail "$variant does not explicitly install $package"
        fi
    done
    if grep -Fq 'missing bootable kernel in live installroot' "$ks" 2>/dev/null; then
        ok "$variant rejects an installroot without a bootable kernel"
    else
        fail "$variant does not validate the installed kernel"
    fi
done

# 10. The live installroot needs sufficient room for the Fedora 45 transaction.
for ks in "$HERE/kickstart/fedora-pop.ks" \
          "$HERE/kickstart/fedora-pop-kde.ks" \
          "$HERE/kickstart/fedora-pop-cinnamon.ks" \
          "$HERE/kickstart/fedora-pop-lts.ks"; do
    root_size="$(sed -nE 's/^part \/ --fstype=ext4 --size=([0-9]+)$/\1/p' "$ks")"
    if [[ "$root_size" =~ ^[0-9]+$ ]] && (( root_size >= 24576 )); then
        ok "$(basename "$ks") installroot is at least 24 GiB"
    else
        fail "$(basename "$ks") installroot must be at least 24 GiB"
    fi
done

# 11. Cinnamon must create the LightDM drop-in directory before writing into it.
for package in lightdm lightdm-gtk xorg-x11-server-Xorg; do
    if grep -Fxq "$package" "$HERE/kickstart/fedora-pop-cinnamon.ks" 2>/dev/null; then
        ok "Cinnamon explicitly installs $package"
    else
        fail "Cinnamon does not explicitly install $package"
    fi
done
if awk '
    /^[[:space:]]*mkdir -p \/etc\/lightdm\/lightdm\.conf\.d$/ { mkdir_line = NR }
    /^[[:space:]]*cat > \/etc\/lightdm\/lightdm\.conf\.d\/50-pop-desktop\.conf/ {
        write_line = NR
    }
    END { exit !(mkdir_line > 0 && write_line > mkdir_line) }
' "$HERE/kickstart/fedora-pop-cinnamon.ks"; then
    ok "Cinnamon creates the LightDM drop-in directory before writing its config"
else
    fail "Cinnamon does not create the LightDM drop-in directory before writing its config"
fi

if [ "$rc" -eq 0 ]; then
    echo "RESULT: PASS"
else
    echo "RESULT: FAIL"
fi
exit "$rc"