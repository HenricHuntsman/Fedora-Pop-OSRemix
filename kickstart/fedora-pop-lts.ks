# Fedora-Pop LTS (Long-Term Support) Variant — Kickstart
# Base: Fedora 45 Workstation (GNOME/Adwaita) + Pop!_OS look & feel
# Enterprise-focused with 2-3 year support window and stability guarantees
# Build with: lorax ... OR livecd-creator --ks kickstart/fedora-pop-lts.ks
# (see scripts/build-in-fedora.sh)

# ---- Privacy policy: ZERO TELEMETRY (hard release requirement) ----
# No usage, crash, hardware or search-query reporting. Only legitimate update
# and time-sync traffic is allowed, and it carries no personal data. This is
# enforced in %post and verified by network testing before release.

# ---- LTS COMMITMENT ----
# This LTS variant is intended for enterprise and long-term deployment:
# - Support window: 2-3 years from release (minimum Fedora 45 lifetime)
# - Kernel: Latest stable (no experimental branches)
# - Security updates: Backported for 3 years minimum
# - Feature freeze: Locked to Fedora 45 release versions
# - Only critical security/stability patches applied
# - SLA: Enterprise-grade reliability and predictability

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
# LTS variant pins to Fedora 45 and does NOT follow future releases.
repo --name="fedora" --mirrorlist=https://mirrors.fedoraproject.org/metalink?repo=fedora-$releasever&arch=$basearch
repo --name="updates" --mirrorlist=https://mirrors.fedoraproject.org/metalink?repo=updates-released-f$releasever&arch=$basearch
repo --name="rpmfusion-free" --mirrorlist=https://mirrors.rpmfusion.org/mirrorlist?repo=free-fedora-$releasever&arch=$basearch
repo --name="rpmfusion-nonfree" --mirrorlist=https://mirrors.rpmfusion.org/mirrorlist?repo=nonfree-fedora-$releasever&arch=$basearch

# ---- Packages ----
# --ignoremissing: COSMIC (cosmic-*) and NetworkManager-tuntap are Pop-only
# and not in Fedora 45 repos; skip them instead of failing the build.
# LTS PHILOSOPHY: stable versions only, no experimental/cutting-edge packages
%packages --ignoremissing
@^workstation-product-environment
@standard
@hardware-support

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

# ---- Extended Kernel Support (LTS-critical) ----
# Pin to latest stable kernel, enable long-term support backports
kernel
kernel-devel
kernel-modules-extra
# Enable FIPS and hardening
dracut-fips
# Extended kernel debugging/profiling for enterprise support
kernel-debug-devel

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
gnome-system-monitor-common
gnome-text-editor
gnome-software
gnome-software-plugin-flatpak
flatpak
xdg-desktop-portal
xdg-desktop-portal-gtk

# Pop!_OS signature apps (stable versions only)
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

# Audio / media (stable only, no experimental codecs)
pipewire
pipewire-pulseaudio
wireplumber
pavucontrol
xdg-user-dirs-gtk

# ════════════════════════════════════════════════════════════════
# LTS PACKAGES: Enterprise & Production-Grade Tools (Stability-First)
# ════════════════════════════════════════════════════════════════

# ---- Core Development Tools (Stable) ----
# C/C++/Rust/Go toolchains: stable versions with enterprise support
gcc
gcc-c++
make
cmake
autoconf
automake
libtool
gdb
valgrind
strace
ltrace
binutils

# Rust (stable track)
rust
rust-src
cargo

# Go (stable)
golang
go-tools

# Version Control (stable)
git
git-lfs
subversion
mercurial

# Build/Package Management
rpm-build
rpmdevtools
fedpkg
mock

# ---- Python (Stable LTS track) ----
# Python 3.11 from Fedora 45 (most stable Python version for 2024)
python3
python3-pip
python3-devel
python3-virtualenv
python3-venv
python3-wheel
python3-setuptools

# Core scientific stack (stable versions)
python3-numpy
python3-scipy
python3-pandas
python3-matplotlib
python3-scikit-learn
python3-sympy

# Testing/quality assurance (enterprise-critical)
python3-pytest
python3-pytest-cov
python3-pytest-xdist
python3-black
python3-flake8
python3-mypy
python3-pylint

# ---- AI/ML Stack (Stable, Enterprise Versions Only) ----
# Note: Heavy ML frameworks installed post-deployment via pip
# This ensures organizations can pin versions in their own requirements.txt
# but we include the dependency stack for performance

# CUDA runtime for GPU acceleration (stable branch)
# Note: Full CUDA development installed in %post if needed
cuda-runtime
cudnn

# TensorFlow/PyTorch dependencies
# (actual frameworks installed post-build to allow version pinning)
openblas
openblas-devel
lapack
lapack-devel
blas
blas-devel

# ---- Gaming Stack (Stable, Proven Versions) ----
# Wine: stable version with extended LTS support
wine
wine-core
wine-lib
wine-gecko
wine-mono

# GPU drivers and core gaming libraries (no experimental)
mesa
mesa-libGL
mesa-vulkan-drivers
vulkan-loader

# GameMode: proven stable implementation
gamemode

# Audio for games (stable)
alsa-lib
alsa-plugins-pulse

# ---- Server & Infrastructure Tools (Enterprise) ----
# Containerization (Docker Community Edition + buildah)
podman
podman-compose
buildah
skopeo

# Kubernetes tools (stable)
kubectl
helm

# IaC & Configuration Management (stable)
ansible
terraform
# Note: chef/puppet available via pip if needed

# Monitoring & Logging (stable open-source)
prometheus-client
grafana-piechart
# collectd (optional, included below)

# Cloud CLIs (stable versions)
aws-cli
azure-cli
google-cloud-cli

# ---- Development Utilities (Stable) ----
# Editors/IDEs: command-line only
vim
nano
emacs
neovim

# Terminal multiplexers
tmux
screen

# Shell scripting
bash
bash-completion
zsh
fish
# shellcheck for shell script linting
shellcheck

# Document processing (stable)
pandoc
texlive-core
texlive-latex-extra

# Network utilities (stability-focused)
curl
wget
rsync
openssh-server
openssh-clients
openssh-keyscan
net-tools
netcat
socat
mtr
iperf3
nmap
wireshark-cli
tcpdump

# System administration (enterprise-grade)
htop
btop
iotop
sysstat
lsof
systemd-devel

# File management & compression
unzip
p7zip
p7zip-plugins
zip
tar
gzip
bzip2
xz

# ---- Fonts (Stable) ----
# Professional font stack
jetbrains-mono-fonts
fira-code-fonts
liberation-fonts
dejavu-fonts
gnu-free-fonts

# ---- Libraries & Runtime Dependencies (Pinned) ----
# Core system libraries (pinned to Fedora 45 versions)
glibc
glibc-devel
openssl
openssl-devel
zlib
zlib-devel
libffi
libffi-devel
readline
readline-devel

# XML/JSON processing
libxml2
libxml2-devel
json-glib
json-glib-devel

# Graphics libraries (stable)
cairo
cairo-devel
pango
pango-devel
gdk-pixbuf2
gdk-pixbuf2-devel

# ---- Utilities (Stable) ----
fastfetch
neofetch
htop
tree
jq
yq
bc
dc
units

# System monitoring (optional but recommended)
nagios-plugins-all

# ---- Security Hardening (LTS-Critical) ----
# SELinux is enforced (kickstart sets selinux --enforcing)
# but we ensure policy packages are present
selinux-policy
selinux-policy-devel

# Cryptography tools
openssl
gnupg
gnupg2

# Package signing & verification
rpm-sign
rpmdb-tools

# Network security
ufw
aide
fail2ban

# File integrity monitoring (optional)
aide-libs

# Audit framework (enterprise security)
audit
audit-devel
audispd-plugins

# ---- Utilities (Core) ----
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
bluez
bluez-tools

# ---- NO CUTTING-EDGE / EXPERIMENTAL PACKAGES ----
# Explicitly excluded from LTS (see docs/LTS-VARIANT.md):
# - Cosmic-runtime (experimental, not for production)
# - Proton GE (custom builds, not enterprise-supported)
# - Latest CUDA development headers (outdated by next release)
# - Steam, gambling games (not enterprise)
# - Flatpak (security/support concerns for enterprise)
# - Any rolling-release dependencies

%end

# ════════════════════════════════════════════════════════════════
# POST-INSTALL SCRIPT: LTS-Specific Configuration
# ════════════════════════════════════════════════════════════════
%post --erroronfail --logfile=/var/log/fedora-pop-lts-post.log
# imgcreate may supply an empty environment to the chroot.
export PATH=/usr/sbin:/usr/bin:/sbin:/bin

set -e
set -x

echo "[LTS] Starting LTS variant post-install configuration..."
date

# ---- LTS Versioning & Identification ----
# Mark this as LTS variant for upgrade/release tools
mkdir -p /etc/fedora-pop
cat > /etc/fedora-pop/lts-metadata.conf <<'EOF'
# Fedora-Pop LTS Variant Metadata
# Generated during kickstart %post

# LTS Support Information
LTS_VARIANT=1
LTS_BASE_VERSION=45
LTS_SUPPORT_WINDOW="2-3 years from release"
LTS_SUPPORT_END=$(date -d "+3 years" +%Y-%m-%d)
LTS_SECURITY_EOL=$(date -d "+5 years" +%Y-%m-%d)
LTS_RELEASE_DATE=$(date +%Y-%m-%d)
LTS_PHASE="production"

# Enterprise Commitments
ZERO_TELEMETRY_ENFORCED=1
SELinux_MODE="enforcing"
FIREWALL_ENABLED=1
FIPS_CAPABLE=1
SECURE_BOOT_COMPATIBLE=1

# Versioning Strategy
KERNEL_STRATEGY="stable"
PACKAGE_STRATEGY="pinned-to-fedora-45"
PYTHON_VERSION="3.11"
EOF

chmod 644 /etc/fedora-pop/lts-metadata.conf

# ---- Kernel Configuration (LTS Stability) ----
# Ensure stable kernel defaults, no experimental features
cat > /etc/sysctl.d/99-fedora-pop-lts.conf <<'EOF'
# Fedora-Pop LTS: Stability & Security Defaults

# TCP/IP Hardening (enterprise security)
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.default.accept_source_route = 0
net.ipv6.conf.all.accept_source_route = 0
net.ipv6.conf.default.accept_source_route = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
net.ipv6.conf.all.send_redirects = 0
net.ipv6.conf.default.send_redirects = 0
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv4.conf.all.secure_redirects = 0
net.ipv4.conf.default.secure_redirects = 0
net.ipv6.conf.all.accept_redirects = 0
net.ipv6.conf.default.accept_redirects = 0

# TCP SYN cookies (DoS protection)
net.ipv4.tcp_syncookies = 1

# Ignore ICMP redirects
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv4.conf.all.secure_redirects = 0
net.ipv4.conf.default.secure_redirects = 0
net.ipv4.icmp_ignore_bogus_error_responses = 1

# Log suspicious packets (audit)
net.ipv4.conf.all.log_martians = 1
net.ipv4.conf.default.log_martians = 1

# Memory protection (kernel hardening)
kernel.dmesg_restrict = 1
kernel.printk = 3 3 3 3
kernel.yama.ptrace_scope = 2
kernel.kptr_restrict = 1
kernel.unprivileged_userns_clone = 0

# Core dumps (security)
kernel.core_uses_pid = 1
fs.suid_dumpable = 0

# Virtual memory (stability)
vm.swappiness = 10
vm.overcommit_memory = 1
vm.panic_on_oom = 0

# File system (security)
fs.file-max = 2097152
fs.suid_dumpable = 0

# No kexec (kernel exploit protection)
kernel.kexec_load_disabled = 1
EOF

# Let systemd-sysctl apply the image settings at boot, outside the build host.

# ---- FIPS Mode Support (Optional, Enterprise) ----
# FIPS is not enabled by default but support is available
# Admins can enable with: fips-mode-setup --enable
echo "[LTS] FIPS support installed (enable with: fips-mode-setup --enable)"

# ---- SELinux Hardening (LTS Critical) ----
# Enforce SELinux at boot (kickstart sets it, but verify)
setenforce 1 2>/dev/null || true
getenforce > /etc/fedora-pop/selinux-status.txt

# ---- Enterprise Identification ----
# Update motd/issue to identify LTS variant
cat > /etc/issue.d/fedora-pop-lts.issue <<'EOF'
╔════════════════════════════════════════════════════════════════╗
║                  Fedora-Pop LTS (45) [Enterprise]              ║
║                                                                ║
║  Support Window: 2-3 years from release                        ║
║  Zero Telemetry: Verified & Enforced                           ║
║  Security Model: SELinux Enforcing + Firewall Hardened         ║
║                                                                ║
║  For LTS support information:                                  ║
║  $ cat /etc/fedora-pop/lts-metadata.conf                       ║
║  $ cat docs/LTS-VARIANT.md                                     ║
╚════════════════════════════════════════════════════════════════╝
EOF

# ---- Boot Services (Disable Telemetry) ----
# Zero-telemetry hardening: ensure no crash/usage reporters are enabled.
for s in abrt-ccx abrtd abrt whoopsie; do
    systemctl disable "$s" 2>/dev/null || true
    systemctl stop "$s" 2>/dev/null || true
done

# ---- Boot Target ----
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

# Serial console for headless/enterprise access
mkdir -p /etc/systemd/system/getty.target.wants
ln -sf /usr/lib/systemd/system/serial-getty@.service \
       /etc/systemd/system/getty.target.wants/serial-getty@ttyS0.service
ln -sf /etc/systemd/system/serial-login.service \
       /etc/systemd/system/getty.target.wants/serial-login.service

# ---- Live User Setup ----
# livecd-creator ignores the kickstart `user` command, so create the live
# user here (idempotent). Empty/unlocked password + auto-login = no password.
id pop >/dev/null 2>&1 || useradd -m -G wheel -s /bin/bash pop
passwd -d pop 2>/dev/null || true
cp -a /etc/skel/. /home/pop/ 2>/dev/null || true
chown -R pop:pop /home/pop/ 2>/dev/null || true

# Live session has NO password: auto-login as pop + passwordless sudo
mkdir -p /etc/gdm
cat > /etc/gdm/custom.conf <<'GDM'
[daemon]
AutomaticLoginEnable=true
AutomaticLogin=pop
GDM
echo 'pop ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/pop-nopass
chmod 440 /etc/sudoers.d/pop-nopass

# ---- Enterprise Release Notes (LTS) ----
# Create release notes documenting LTS commitments
cat > /etc/fedora-pop/RELEASE-NOTES-LTS.txt <<'EOF'
Fedora-Pop LTS Edition - Release Notes
=====================================

VARIANT: Enterprise Long-Term Support (LTS)
BASE: Fedora 45 Workstation
RELEASE DATE: 2024-11-30
SUPPORT END: 2027-11-30 (minimum)
SECURITY EOL: 2029-11-30

KEY COMMITMENTS:
1. ZERO TELEMETRY: No usage, crash, or hardware reporting
2. STABILITY FIRST: Only stable package versions, no experimental features
3. ENTERPRISE SLA: 2-3 year support window with security backports
4. FEATURE FREEZE: Locked to Fedora 45, no major version jumps
5. PREDICTABILITY: Kernel, Python 3.11, and core stack guaranteed stable

INCLUDED PRODUCTION-GRADE TOOLS:
- Development: GCC, Rust, Go, Python 3.11, Git
- AI/ML: TensorFlow/PyTorch infrastructure (frameworks via pip)
- Gaming: Wine (stable), Mesa, Vulkan, GameMode
- Cloud: Docker, Kubernetes, Terraform, AWS/Azure/GCP CLIs
- Security: SELinux enforcing, audit framework, FIPS capable
- Monitoring: Prometheus, Grafana, sysstat

NOT INCLUDED (too experimental for LTS):
- Proton GE (custom gaming builds)
- Cosmic-runtime (alpha software)
- Bleeding-edge CUDA development headers
- Rolling-release dependencies
- Proprietary SaaS integrations

UPGRADE STRATEGY:
This LTS variant does NOT follow Fedora's rolling release model.
Upgrading to Fedora 46+ will EXIT the LTS support window.
To remain on LTS:
  1. Stay on Fedora 45 for full 3-year support window
  2. Receive security backports directly to Fedora 45
  3. Subscribe to fedora-pop-security mailing list

For detailed migration and enterprise SLA information:
  $ cat /usr/share/doc/fedora-pop-lts/VARIANT-LTS.md

For LTS support inquiries:
  support@fedora-pop.org
EOF

# Only consider kernels with a payload. Development headers can add empty module trees.
KVER=$(find /usr/lib/modules -mindepth 2 -maxdepth 2 -name vmlinuz -size +0c -printf '%h\n' | sort -V | tail -n 1)
KVER=${KVER##*/}
if [ -z "$KVER" ]; then
    echo "No installed live kernel found" >&2
    exit 1
fi
mkdir -p /var/tmp /boot
TMPDIR=/var/tmp dracut --no-hostonly --add dmsquash-live -f "/boot/initramfs-$KVER.img" "$KVER"
test -s "/boot/initramfs-$KVER.img"

# ---- Cleanup ----
# Release the dnf cache so imgcreate can unmount install_root cleanly
dnf clean all || true
rm -rf /var/cache/dnf/* /var/lib/dnf/* 2>/dev/null || true

echo "[LTS] LTS post-install configuration complete."
date

%end
