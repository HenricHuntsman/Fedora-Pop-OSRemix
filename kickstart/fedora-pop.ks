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
# `part /` gives the live installroot a 24 GiB ext4 image. The 12 GiB image
# exhausted space during the Fedora 45 RPM transaction. --flat-squashfs squashes the root filesystem
# directly into /LiveOS/squashfs.img (no nested rootfs.img), which is what the
# live initramfs (dracut-live) expects in order to boot.
zerombr
clearpart --all --initlabel
part / --fstype=ext4 --size=24576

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
# Explicit boot kernel and modules, not merely headers or development files.
kernel
kernel-core
kernel-modules-core
kernel-modules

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

# ════════════════════════════════════════════════════════════════
# TIER 1: AI/ML Stack (PyTorch, TensorFlow, CUDA) ⭐⭐⭐
# ════════════════════════════════════════════════════════════════
# Python for AI/ML
python3
python3-pip
python3-devel
python3-virtualenv
python3-venv
python3-wheel
python3-numpy
python3-scipy
python3-pandas
python3-matplotlib
python3-scikit-learn
python3-jupyter
python3-notebook
python3-ipython

# CUDA and GPU support (NVIDIA)
cuda
cuda-toolkit
cuda-nsight
cudnn
tensorrt

# Deep Learning frameworks (available via pip, but repo versions if available)
# Install via pip post-install for latest versions

# Node.js for web-based AI tools
nodejs
npm

# ════════════════════════════════════════════════════════════════
# TIER 2: Gaming Stack (Proton, Wine, GPU optimization) ⭐⭐⭐
# ════════════════════════════════════════════════════════════════
# Wine for gaming
wine
wine-devel
wine-gecko
wine-mono
wine-core
wine-lib

# Proton (Steam games compatibility layer)
proton-ge-custom
steam-runtime
steam-runtime-launch-service

# GPU drivers and tools
mesa
mesa-libGL
mesa-vulkan-drivers
vulkan-loader
vulkan-tools

# Gaming utilities
gamemode
gamescope
mangohud
vkBasalt

# Audio for games
alsa-lib
alsa-plugins-pulse
pulseaudio-libs

# ════════════════════════════════════════════════════════════════
# TIER 3: Development Tools (All Languages) ⭐⭐⭐
# ════════════════════════════════════════════════════════════════
# Python (enhanced)
python3-black
python3-flake8
python3-mypy
python3-pytest
python3-pytest-cov

# Go
golang
golang-bin
go-tools

# Rust
rust
rust-src
rust-analyzer
cargo

# Node.js (enhanced)
nodejs
npm
yarn

# Java
java-latest-openjdk
java-latest-openjdk-devel
java-latest-openjdk-headless
maven
gradle

# C/C++ (enhanced)
gcc
gcc-c++
make
cmake
gdb
llvm
llvm-devel
clang
clang-tools-extra

# PHP
php
php-cli
php-common

# Ruby
ruby
ruby-devel
rubygems

# Perl
perl
perl-devel

# Git and version control
git
git-lfs
gh
gitg
gitk

# IDEs and editors
code
vim-enhanced
neovim
nano
emacs

# Build tools
autoconf
automake
libtool
pkg-config
gettext

# Documentation
doxygen
graphviz
sphinx

# ════════════════════════════════════════════════════════════════
# TIER 4: Performance Optimization ⭐⭐⭐
# ════════════════════════════════════════════════════════════════
# System tuning
tuned
tuned-utils
tuned-profiles-default
tuned-profiles-realtime

# CPU frequency scaling
cpupower
cpufrequtils

# I/O optimization
iotop
iostat
sysstat
blktrace

# Memory optimization
numactl
hugepages

# Kernel headers for custom modules
kernel-devel
kernel-headers

# System monitoring (enhanced)
htop
btop
iotop
nethogs
lm-sensors
nvtop
gpu-top

# ════════════════════════════════════════════════════════════════
# TIER 5: Containerization & Cloud ⭐⭐
# ════════════════════════════════════════════════════════════════
docker
docker-compose
podman
podman-compose
buildah
skopeo

# Cloud tools
aws-cli
google-cloud-cli
azure-cli
terraform
kubectl
helm

# ════════════════════════════════════════════════════════════════
# TIER 6: Security & System Administration ⭐⭐
# ════════════════════════════════════════════════════════════════
# Firewall and network
firewalld
fail2ban
ufw
net-tools
iputils
netcat
nmap
wireshark

# Encryption and security
openssl
cryptsetup
gnupg2
gnupg2-smime

# System audit and monitoring
audit
aide
lynis

# Antivirus (optional but recommended)
clamav
clamav-update

# SSH tools
openssh-clients
openssh-server
openssh-server-sysupdate

# ════════════════════════════════════════════════════════════════
# TIER 7: Multimedia & Content Creation ⭐
# ════════════════════════════════════════════════════════════════
# Video/Audio
vlc
ffmpeg
obs-studio
audacity
handbrake
kdenlive

# Image editing
gimp
inkscape
krita

# 3D modeling
blender

# ════════════════════════════════════════════════════════════════
# TIER 8: System Utilities & Quality of Life ⭐
# ════════════════════════════════════════════════════════════════
# Terminal enhancements
zsh
fish
alacritty
kitty
tmux
screen

# File management
gparted
gnome-disks
partitionmanager
cryptsetup

# Archive tools
p7zip
p7zip-plugins
unrar
bzip2
gzip
xz

# System utilities
bash-completion
zsh-completion
man-db
info
time
bc
ncdu

# Disk usage
du
df
ncdu
baobab

# API testing
curl
wget
httpie
postman

# Database clients
pgadmin4
mysql-community-server
sqlite
redis

# ════════════════════════════════════════════════════════════════
# TIER 9: Shells & Terminal Emulators ⭐
# ════════════════════════════════════════════════════════════════
bash
zsh
fish
ksh

# Terminal
alacritty
kitty
gnome-terminal

# ════════════════════════════════════════════════════════════════
# TIER 10: Additional Libraries & Dependencies ⭐
# ════════════════════════════════════════════════════════════════
# Development libraries
openssl-devel
zlib-devel
readline-devel
sqlite-devel
bzip2-devel
xz-devel

# Graphics libraries
libX11-devel
libXinerama-devel
libXrandr-devel
libXrender-devel

# Audio libraries
alsa-lib-devel
pulseaudio-devel
jack-audio-connection-kit-devel

# Network libraries
libcurl-devel
openssl-devel
libssh2-devel

# Fonts (expanded)
jetbrains-mono-fonts
inter-fonts
fira-code-fonts
liberation-fonts
google-noto-fonts
google-noto-cjk-fonts
google-noto-emoji-fonts

# Locale and language support
glibc-langpack-en
glibc-langpack-es
glibc-langpack-fr
glibc-langpack-de
glibc-langpack-ja
glibc-langpack-zh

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
# Keep both graphical and serial consoles for headless access and test automation.
bootloader --append="quiet splash console=tty0 console=ttyS0,115200n8 "

# ---- Post-install (chroot): apply the Fedora-Pop overlay ----
%post --erroronfail
# livecd-creator can leave PATH unexported for dracut-install.
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
set -eux

# Use only the prepared overlay bind-mounted by patch-imgcreate.py.
# Never fall back to the unfiltered source tree.
OVERLAY=/mnt/fedora-pop-overlay
if [ ! -d "$OVERLAY" ]; then
    echo "Missing prepared Fedora-Pop overlay" >&2
    exit 1
fi
echo "Prepared overlay source: $OVERLAY"
rsync -a "$OVERLAY"/ /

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
KVER=$(find /usr/lib/modules -mindepth 1 -maxdepth 1 -type d -printf "%f\n" | sort -V | tail -1)
if [ -z "$KVER" ] || { [ ! -s "/usr/lib/modules/$KVER/vmlinuz" ] && [ ! -s "/boot/vmlinuz-$KVER" ]; }; then
    echo "[fedora-pop] ERROR: missing bootable kernel in live installroot" >&2
    exit 1
fi
echo "[fedora-pop] initramfs KVER=${KVER:-<none>}"
# ALWAYS regenerate the initramfs. A pre-existing /boot/initramfs-$KVER.img (from
# the kernel package) already contains the default Plymouth config + spinner
# theme, so the old `[ ! -f ... ]` guard silently skipped dracut and the live
# initramfs never got the fedora-pop theme -> early boot showed the default
# splash. Force a rebuild so plymouthd.conf (Theme=fedora-pop) and the theme
# assets are baked into the initramfs, then self-verify.
mkdir -p /var/tmp
dracut_tmp=/var/tmp
# livecd-creator mounts its workspace-backed package cache here.
if mountpoint -q /var/cache/dnf; then
    dracut_tmp=/var/cache/dnf
fi
df -h /boot "$dracut_tmp"
df -i /boot "$dracut_tmp"
if ! TMPDIR="$dracut_tmp" dracut -f "/boot/initramfs-$KVER.img" "$KVER" \
    > /var/log/fp-dracut.log 2>&1; then
    cat /var/log/fp-dracut.log >&2
    exit 1
fi
test -s "/boot/initramfs-$KVER.img" || {
    echo "[fedora-pop] ERROR: dracut did not create the live initramfs" >&2
    exit 1
}
# Self-verify: the fedora-pop theme must be present in the initramfs.
if ! lsinitrd "/boot/initramfs-$KVER.img" 2>/dev/null | grep -q 'fedora-pop'; then
    echo "[fedora-pop] ERROR: fedora-pop theme missing from initramfs" >&2
    exit 1
fi
echo "[fedora-pop] VERIFIED: fedora-pop theme present in initramfs"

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
if [ -f /etc/systemd/system/fedora-pop-autoinstall.service ]; then
    ln -sf /etc/systemd/system/fedora-pop-autoinstall.service \
           /etc/systemd/system/multi-user.target.wants/fedora-pop-autoinstall.service
fi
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
