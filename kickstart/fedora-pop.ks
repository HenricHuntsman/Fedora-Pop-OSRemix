# Fedora-Pop Remix — Kickstart
# Base: Fedora 45 Workstation (GNOME/Adwaita) + Pop!_OS look & feel
# Build with: lorax ... OR livecd-creator --ks kickstart/fedora-pop.ks
# (see scripts/build-in-fedora.sh)

# ---- Privacy policy: ZERO TELEMETRY (hard release requirement) ----
# No usage, crash, hardware or search-query reporting. Only legitimate update
# and time-sync traffic is allowed, and it carries no personal data. This is
# enforced in %post and verified by network testing before release.

# ---- Basic system ----
cmdline
# graphical (NOT text): `text` makes anaconda set default.target to
# multi-user.target, so the installed system never starts the display manager
# and there is no graphical login. `graphical` sets graphical.target.
graphical
keyboard --vckeymap=us --xlayouts='us'
lang en_US.UTF-8
timezone --utc America/New_York
authselect --passalgo=sha512 --useshadow
selinux --enforcing
 firewall --enabled --service=ssh
network --bootproto=dhcp --device=link --activate
rootpw --iscrypted --lock
# No hardcoded password: the live session auto-logs in (see %post) and the
# installed system asks you to create your own user/password in Anaconda.
user --name=pop --groups=wheel

# ---- Filesystem ----
# `part /` gives the installroot a dedicated 12 GiB ext4 image (the container's
# /var/tmp is too small). --flat-squashfs then squashes that root filesystem
# directly into /LiveOS/squashfs.img (no nested rootfs.img), which is what the
# live initramfs (dracut-live) expects in order to boot.
zerombr
clearpart --all --initlabel
part / --fstype=ext4 --size=12288

# ---- Repositories ----
# Match the Fedora 45 container repos ($releasever expands to 45).
repo --name="fedora" --mirrorlist=https://mirrors.fedoraproject.org/metalink?repo=fedora-$releasever&arch=$basearch
repo --name="updates" --mirrorlist=https://mirrors.fedoraproject.org/metalink?repo=updates-released-f$releasever&arch=$basearch
repo --name="rpmfusion-free" --mirrorlist=https://mirrors.rpmfusion.org/mirrorlist?repo=free-fedora-$releasever&arch=$basearch
repo --name="rpmfusion-nonfree" --mirrorlist=https://mirrors.rpmfusion.org/mirrorlist?repo=nonfree-fedora-$releasever&arch=$basearch

# ---- Packages ----
# --ignoremissing: COSMIC (cosmic-*) and NetworkManager-tuntap are Pop-only
# and not in Fedora 45 repos; skip them instead of failing the build.
%packages --ignoremissing
@^workstation-product-environment
@standard
@hardware-support

# NVIDIA proprietary drivers
akmod-nvidia
xorg-x11-drv-nvidia-cuda

# Boot / EFI: livecd-creator copies shimx64.efi + gcdx64.efi from the
# installroot to build a UEFI-bootable ISO; without these the ISO is BIOS-only.
shim-x64
grub2-efi-x64
grub2-efi-x64-cdboot
mokutil
# dracut-live provides the live initramfs modules (livenet, dmsquash-live,
# pollcdrom) that 99-liveos.conf requests; without it dracut cannot build the
# live initramfs and the ISO has no initrd0.img.
dracut-live

# Installer (Anaconda) — REQUIRED so the live ISO can actually install to disk.
# livecd-creator does NOT pull these in automatically; without them the image
# boots to a live desktop but has no installer. livesys-scripts provides the
# live-environment systemd services, efibootmgr/grub2-pc for the installed
# bootloader.
anaconda
anaconda-install-env-deps
anaconda-live
anaconda-webui
livesys-scripts
efibootmgr
grub2-pc
grub2-pc-modules

# Core desktop / Pop feel
gnome-shell
gnome-control-center
gnome-terminal
gnome-tweaks
gnome-extensions-app
gnome-shell-extension-user-theme
nautilus
eog
evince
file-roller
gnome-calculator
gnome-calendar
gnome-characters
gnome-contacts
gnome-clocks
gnome-font-viewer
gnome-logs
gnome-system-monitor
gnome-text-editor
gnome-software
gnome-software-plugin-flatpak
flatpak
xdg-desktop-portal
xdg-desktop-portal-gtk

# Pop!_OS signature apps
cosmic-edit
cosmic-files
cosmic-term
cosmic-settings
cosmic-panel
cosmic-app-library
cosmic-comp
cosmic-icons

# Theming / look
adwaita-icon-theme
adwaita-cursor-theme
adwaita-mono-fonts
adwaita-sans-fonts
papirus-icon-theme
gnome-themes-extra
gtk2-engines
gnome-backgrounds
# NOTE: install only the GNOME backgrounds. The `f45-backgrounds` meta pulls
# f45-backgrounds-{xfce,kde,mate,budgie}, which drag in whole XFCE/KDE stacks
# (xfdesktop, xfwm4, kf5/kf6, plasma-breeze) as dependencies — unwanted bloat.
f45-backgrounds-gnome

# Audio / media
pipewire
pipewire-pulseaudio
wireplumber
pavucontrol
xdg-user-dirs-gtk

# Utilities
git
curl
wget
vim
nano
htop
fastfetch
neofetch
unzip
p7zip
p7zip-plugins
rsync
bash-completion
NetworkManager
NetworkManager-wifi
NetworkManager-tuntap
bluez
bluez-tools

# Fonts
jetbrains-mono-fonts
inter-fonts
fira-code-fonts

# AI / local inference
nodejs
npm
python3
python3-pip

# Exclude things that fight the Pop look / are heavy
-gnome-shell-extension-background-logo
-gnome-initial-setup
-gnome-user-docs
-yelp
# Bloat: per-DE backgrounds and qemu user-mode emulation (multi-arch) are not
# needed on a live desktop image.
-f45-backgrounds-budgie
-f45-backgrounds-kde
-f45-backgrounds-mate
-f45-backgrounds-xfce
-qemu-user-static*
# NOTE: abattis-cantarell-fonts is intentionally NOT excluded: plymouth-theme-spinner
# hard-requires font(cantarelllight). It stays installed but unused (theme uses Adwaita Sans).

%end

# ---- Bootloader ----
# NOTE: trailing space is required — livecd-creator concatenates the template's
# "rd.live.overlay.overlayfs rhgb" directly after this string, and without it the
# kernel sees one bogus token "splashrd.live.overlay.overlayfs".
# Do NOT include "rhgb" here: the template appends it, so ours would duplicate it.
# --location is intentionally omitted so anaconda picks mbr (BIOS) or efi (UEFI).
bootloader --append="quiet splash "

# ---- Post-install (chroot): apply the Fedora-Pop overlay ----
%post --erroronfail
set -eux

# Overlay is staged by the build. livecd-creator bind-mounts the build repo
# at /run/install/repo during %post; fall back to other known locations.
OVERLAY=""
for c in /mnt/fedora-pop-overlay /run/install/repo/overlay /mnt/install/repo/overlay /run/install/overlay /work/overlay; do
    if [ -d "$c" ]; then OVERLAY="$c"; break; fi
done
echo "[fedora-pop] overlay source: ${OVERLAY:-<none>}"
if [ -n "$OVERLAY" ]; then
    rsync -a "$OVERLAY"/ /
fi

# ---- Plymouth: select the Fedora-Pop boot theme (RPM-conflict-free) ----
# Fedora's plymouth-theme-spinner RPM owns /usr/share/plymouth/themes/spinner,
# so the remix must NOT write into that (or any RPM-owned) theme dir. Instead
# the overlay ships a dedicated `fedora-pop` theme (/usr/share/plymouth/themes/
# fedora-pop) and we select it here. plymouthd.conf is written BEFORE dracut so
# the theme is baked into the live initramfs; the file also persists into the
# installed rootfs, so Anaconda's dracut run keeps the same theme. This is the
# single source of truth for every DragonNova/Fedora-Pop build version.
mkdir -p /etc/plymouth
cat > /etc/plymouth/plymouthd.conf <<'PLYMOUTH'
[Daemon]
Theme=fedora-pop
ShowDelay=0
PLYMOUTH
echo "[fedora-pop] plymouth default theme -> fedora-pop"

# Generate the live initramfs. The kernel's own scriptlet cannot run dracut in
# the chroot, so /boot ends up with vmlinuz but no initramfs, and livecd-creator
# only copies an existing initramfs into the ISO. Build it here with the live
# modules (dmsquash-live/livenet/pollcdrom come from 99-liveos.conf).
KVER=$(basename "$(ls -d /usr/lib/modules/*/ 2>/dev/null | head -1)")
echo "[fedora-pop] initramfs KVER=${KVER:-<none>}"
# ALWAYS regenerate the initramfs. A pre-existing /boot/initramfs-$KVER.img (from
# the kernel package) already contains the default Plymouth config + spinner
# theme, so the old `[ ! -f ... ]` guard silently skipped dracut and the live
# initramfs never got the fedora-pop theme -> early boot showed the default
# splash. Force a rebuild so plymouthd.conf (Theme=fedora-pop) and the theme
# assets are baked into the initramfs, then self-verify.
if [ -n "$KVER" ]; then
    mkdir -p /var/tmp
    TMPDIR=/var/tmp dracut -f "/boot/initramfs-$KVER.img" "$KVER" \
        > /var/log/fp-dracut.log 2>&1 || true
    echo "[fedora-pop] dracut done; tail of log:"
    tail -5 /var/log/fp-dracut.log || true
    ls -l "/boot/initramfs-$KVER.img" || true
    # Self-verify: the fedora-pop theme must be present in the initramfs.
    if lsinitrd "/boot/initramfs-$KVER.img" 2>/dev/null | grep -q 'fedora-pop'; then
        echo "[fedora-pop] VERIFIED: fedora-pop theme present in initramfs"
    else
        echo "[fedora-pop] WARNING: fedora-pop theme NOT in initramfs (early boot will use default)"
    fi
fi

# Rebuild schema + icon caches so defaults take effect first boot
glib-compile-schemas /usr/share/glib-2.0/schemas || true
gtk-update-icon-cache -f -t /usr/share/icons/Adwaita || true
gtk-update-icon-cache -f -t /usr/share/icons/Fedora-Pop || true

# Build the dconf system databases (desktop defaults + GDM login screen)
dconf update || true

# The Fedora-Pop GNOME shell / GDM theme is shipped pre-compiled in the
# overlay at /usr/share/gnome-shell/gnome-shell-theme.gresource (the installroot
# has no glib-compile-resources). The overlay rsync above installs it, so the
# login screen and desktop share the same Fedora-Pop look.

# Enable first-run + theme services deterministically. `systemctl enable` cannot
# resolve units in the offline livecd chroot (no running PID 1), so create the
# target symlinks directly. ExecStart scripts ship in the overlay (/usr/bin).

# CRITICAL: boot to the graphical target. Without this anaconda leaves the
# installed system on multi-user.target, so the display manager (cosmic-greeter)
# never starts and there is no graphical login — only a text console.
mkdir -p /etc/systemd/system
ln -sf /usr/lib/systemd/system/graphical.target \
       /etc/systemd/system/default.target

mkdir -p /etc/systemd/system/multi-user.target.wants \
         /etc/systemd/system/graphical-session.target.wants
ln -sf /etc/systemd/system/fedora-pop-setup.service \
       /etc/systemd/system/multi-user.target.wants/fedora-pop-setup.service
ln -sf /usr/lib/systemd/system/fedora-pop-theme.service \
       /etc/systemd/system/graphical-session.target.wants/fedora-pop-theme.service
# Gated automated installer (only active when fedora-pop.install=1 is on the
# kernel cmdline; ConditionKernelCommandLine makes it a no-op otherwise).
ln -sf /etc/systemd/system/fedora-pop-autoinstall.service \
       /etc/systemd/system/multi-user.target.wants/fedora-pop-autoinstall.service
# Serial console getty for headless/serial development access. systemd's
# getty generator normally creates this from `console=ttyS0`, but enable it
# explicitly so an installed system always exposes a serial login.
mkdir -p /etc/systemd/system/getty.target.wants
ln -sf /usr/lib/systemd/system/serial-getty@.service \
       /etc/systemd/system/getty.target.wants/serial-getty@ttyS0.service
# The stock serial-getty@.service does not spawn under the virtual hardware
# (BindsTo=dev-%i.device never activates); serial-login.service is a dedicated
# unit that runs agetty -> /bin/login with full PAM authentication.
ln -sf /etc/systemd/system/serial-login.service \
       /etc/systemd/system/getty.target.wants/serial-login.service

# livecd-creator ignores the kickstart `user` command, so create the live
# user here (idempotent). Empty/unlocked password + auto-login = no password.
id pop >/dev/null 2>&1 || useradd -m -G wheel -s /bin/bash pop
passwd -d pop 2>/dev/null || true
# Seed the live user's home from skel
cp -a /etc/skel/. /home/pop/ 2>/dev/null || true
chown -R pop:pop /home/pop 2>/dev/null || true

# Live session has NO password: auto-login as pop + passwordless sudo so the
# desktop and the Anaconda installer work without credentials. (The installed
# system is unaffected — Anaconda creates the real user with a real password.)
mkdir -p /etc/gdm
cat > /etc/gdm/custom.conf <<'GDM'
[daemon]
AutomaticLoginEnable=true
AutomaticLogin=pop
GDM
echo 'pop ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/pop-nopass
chmod 440 /etc/sudoers.d/pop-nopass

# (The live user is created above with an empty, unlocked password so GDM
# auto-login reaches the desktop. Installed systems are unaffected: Anaconda
# creates the real user with a real password.)

# Zero-telemetry hardening: ensure no crash/usage reporters are enabled. None
# are expected in the package set (audited), but disable defensively so a
# future dependency change cannot silently enable phone-home behaviour.
for s in abrt-ccx abrtd abrt whoopsie; do
    systemctl disable "$s" 2>/dev/null || true
done

# Release the dnf cache so imgcreate can unmount install_root cleanly
dnf clean all || true
rm -rf /var/cache/dnf/* /var/lib/dnf/* 2>/dev/null || true
%end
