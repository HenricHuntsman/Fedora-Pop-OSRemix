# Fedora-Pop Minimal (Lightweight) Remix — Kickstart
# Base: Fedora 45 Workstation with minimal footprint
# Target: Resource-constrained systems, fast boot, small ISO
# Build with: sudo lorax -p Fedora-Pop-Minimal -v 45 -r 45 -s https://mirrors.fedoraproject.org/metalink?repo=fedora-$releasever&arch=$basearch -s https://mirrors.fedoraproject.org/metalink?repo=updates-released-f$releasever&arch=$basearch --ksfile kickstart/fedora-pop-minimal.ks

# ---- Basic system ----
cmdline
graphical
keyboard --vckeymap=us --xlayouts='us'
lang en_US.UTF-8
timezone --utc America/New_York
authselect --passalgo=sha512 --useshadow
selinux --enforcing
firewall --enabled --service=ssh
network --bootproto=dhcp --device=link --activate
rootpw --iscrypted --lock
user --name=pop --groups=wheel

# ---- Filesystem ----
zerombr
clearpart --all --initlabel
# Reduced to 8GB for minimal footprint
part / --fstype=ext4 --size=8192

# ---- Repositories ----
repo --name="fedora" --mirrorlist=https://mirrors.fedoraproject.org/metalink?repo=fedora-$releasever&arch=$basearch
repo --name="updates" --mirrorlist=https://mirrors.fedoraproject.org/metalink?repo=updates-released-f$releasever&arch=$basearch
repo --name="rpmfusion-free" --mirrorlist=https://mirrors.rpmfusion.org/mirrorlist?repo=free-fedora-$releasever&arch=$basearch
repo --name="rpmfusion-nonfree" --mirrorlist=https://mirrors.rpmfusion.org/mirrorlist?repo=nonfree-fedora-$releasever&arch=$basearch

# ---- Packages ----
# Minimal package selection focused on core functionality
# Excludes: debuginfo, docs, devel (unless essential)
%packages --ignoremissing --excludedocs --nobase
# Minimal workstation
@^workstation-product-environment
@standard
@hardware-support

# Boot / EFI
shim-x64
grub2-efi-x64
grub2-efi-x64-cdboot
mokutil
dracut-live

# Installer
anaconda
anaconda-install-env-deps
anaconda-live
anaconda-webui
livesys-scripts
efibootmgr
grub2-pc
grub2-pc-modules

# Core minimal desktop (GNOME)
gnome-shell
gnome-control-center
gnome-terminal
nautilus
gnome-system-monitor

# Minimal utilities
git
curl
wget
vim
nano
htop
fastfetch
unzip
rsync
bash-completion
NetworkManager
NetworkManager-wifi

# NVIDIA drivers (slim)
akmod-nvidia
xorg-x11-drv-nvidia-cuda

# Audio/Media
pipewire
wireplumber

# Python (AI/ML support, minimal)
python3
python3-pip
python3-numpy
python3-scipy
python3-pandas
python3-matplotlib
python3-scikit-learn
python3-ipython

# CUDA (AI/ML support, minimal)
cuda
cudnn

# Node.js
nodejs
npm

# Wine for gaming (minimal)
wine
wine-core
wine-lib

# Mesa for graphics
mesa
mesa-libGL
mesa-vulkan-drivers
vulkan-loader

# Gaming essentials
proton-ge-custom
steam-runtime
gamemode
mangohud

# Go
golang

# Rust
rust
cargo

# Remove these
-ModemManager
-PackageKit
-PackageKit-command-not-found
-abrt
-audit
-cups
-cups-browsed
-firewalld
-gnome-software-plugin-snap
-ibus-typing-booster
-iscsid
-nfs-utils
-opensc
-pcsc-lite
-sane-backends
-tripwire
-xsane
-yelp

%end

# ---- Post-installation script ----
%post

# System optimization flags
sed -i 's/^#parallel/parallel/' /etc/makepkg.conf

# Disable unnecessary services
systemctl disable avahi-daemon.service 2>/dev/null || true
systemctl disable cups.service 2>/dev/null || true
systemctl disable cups-browsed.service 2>/dev/null || true
systemctl disable iscsid.service 2>/dev/null || true
systemctl disable mdmonitor.service 2>/dev/null || true
systemctl disable multipathd.service 2>/dev/null || true

# Optimize kernel parameters for performance
cat >> /etc/sysctl.d/99-performance-tuning.conf << 'SYSCTLEOF'
# Performance Tuning
vm.swappiness=10
fs.file-max=4194304
net.ipv4.tcp_fin_timeout=10
net.ipv4.tcp_tw_reuse=1
vm.max_map_count=262144
vm.dirty_ratio=10
vm.dirty_background_ratio=5
SYSCTLEOF

# Configure I/O scheduler
mkdir -p /etc/udev/rules.d
cat > /etc/udev/rules.d/80-io-scheduler.rules << 'UDEVEOF'
ACTION=="add|change", KERNEL=="sd*", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"
ACTION=="add|change", KERNEL=="nvme*", ATTR{queue/scheduler}="none"
ACTION=="add|change", KERNEL=="mmcblk*", ATTR{queue/scheduler}="mq-deadline"
UDEVEOF

# Remove unnecessary documentation
rm -rf /usr/share/doc/*
rm -rf /usr/share/man/*

# Remove unnecessary localization (keep only en_US)
for dir in /usr/share/locale/*; do
  if [[ "$(basename "$dir")" != "en" && "$(basename "$dir")" != "en_US" && "$(basename "$dir")" != "C" ]]; then
    rm -rf "$dir"
  fi
done

# Remove unnecessary fonts (keep essential only)
mkdir -p /usr/share/fonts/keep
if [ -d /usr/share/fonts/dejavu ]; then
  cp -r /usr/share/fonts/dejavu /usr/share/fonts/keep/
fi
if [ -d /usr/share/fonts/liberation ]; then
  cp -r /usr/share/fonts/liberation /usr/share/fonts/keep/
fi
# Remove old fonts and restore kept ones
find /usr/share/fonts -type d -not -path "*/keep*" -exec rm -rf {} + 2>/dev/null || true
mv /usr/share/fonts/keep/* /usr/share/fonts/
rmdir /usr/share/fonts/keep

# Remove extra themes (keep minimal GNOME theme)
mkdir -p /usr/share/themes/keep
if [ -d /usr/share/themes/Adwaita ]; then
  cp -r /usr/share/themes/Adwaita /usr/share/themes/keep/
fi
find /usr/share/themes -type d -not -path "*/keep*" -exec rm -rf {} + 2>/dev/null || true
mv /usr/share/themes/keep/* /usr/share/themes/
rmdir /usr/share/themes/keep

# Clean package cache
dnf clean all
dnf clean metadata
rm -rf /var/cache/dnf/*

# Remove unnecessary files
rm -rf /usr/share/backgrounds/* 2>/dev/null || true
rm -rf /usr/share/pixmaps/*.png 2>/dev/null || true
rm -rf /usr/share/icons/*/source 2>/dev/null || true

# Optimize services for faster startup
mkdir -p /etc/systemd/system-preset
echo "disable emergency.service" > /etc/systemd/system-preset/99-emergency.preset
echo "disable emergency.target" >> /etc/systemd/system-preset/99-emergency.preset

# Reduce journal size
mkdir -p /etc/systemd
echo "SystemMaxUse=50M" >> /etc/systemd/journald.conf
echo "SystemKeepFree=100M" >> /etc/systemd/journald.conf

# Enable parallel startup
mkdir -p /etc/systemd/system.conf.d
cat > /etc/systemd/system.conf.d/optimize.conf << 'SYSTEMDEOF'
[Manager]
DefaultLimitNOFILE=65536
DefaultLimitNPROC=65536
# Increase parallelism
# (systemd will auto-detect and use all CPU cores)
SYSTEMDEOF

# Remove -dbg and -devel packages that may have been pulled in
dnf remove -y '*-dbg' '*-devel' 2>/dev/null || true

# Final cache clean
dnf clean all

%end

# ---- Anaconda post-installation (runs in live environment) ----
%post --nochroot

# Configure grub for performance
echo 'GRUB_CMDLINE_LINUX="mitigations=off nohz=off skew_tick=1 raid=noautodetect ipv6.disable=1"' >> /etc/default/grub

# Pop!_OS styling (minimal)
# Theme integration would go here

%end
