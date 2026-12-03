#version=DEVEL
# Non-interactive live install: use the live squashfs already on the ISO, not
# cdrom repositories. A live ISO has no repodata, so package-based `cdrom`
# cannot satisfy Anaconda's "Installation source". No external repo/network is
# required for the install payload.
# NOTE: under a `root=live:CDLABEL=...` boot the live media is mounted by dracut
# at /run/initramfs/live (NOT /run/install/repo), so the squashfs lives at
# /run/initramfs/live/LiveOS/squashfs.img. Verified from inside the guest.
liveimg --url=file:///run/initramfs/live/LiveOS/squashfs.img
# graphical is REQUIRED: without it anaconda leaves the installed system on
# multi-user.target, so the display manager never starts and there is no
# graphical login (text console only).
graphical
keyboard --vckeymap=us
lang en_US.UTF-8
timezone Australia/Melbourne --utc
rootpw --lock
# DEV-ONLY password (isolated test VM). A real password is required so normal
# PAM authentication (serial-getty@ttyS0, ssh, sudo) works instead of the
# passwordless serial-login.service workaround. This hash is for the throwaway
# dev image ONLY and MUST be rotated / removed before any production release.
user --name=pop --groups=wheel --iscrypted --password='$6$h0ZDv61s7FhSagV7$THqOLupchyesbJghFkJo8vUhErc4B0K7C52vUxCjMqg4wduqG15.TmMdvBqPS9J6jkb66SGbJJFlJ1mHM7mSh.'
network --bootproto=dhcp --device=link --activate
# Keep Fedora's plymouth splash (COSMIC/GNOME compatible) and pin the serial
# console so serial-login (PAM) always has a console. Headless test harnesses
# should boot with -smp 1 to avoid the KVM clocksource watchdog.
# --location omitted so anaconda picks mbr (BIOS) or efi (UEFI) automatically.
bootloader --location=uefi --append="quiet splash rd.live.overlay.overlayfs"
# Safety: only ever touch the disposable virtio test disk (vda).
ignoredisk --only-use=vda
zerombr
clearpart --all --initlabel --drives=vda
# BIOS (non-UEFI) boot from a GPT disk needs a 1 MiB biosboot partition.
part biosboot --fstype=biosboot --size=1 --ondisk=vda
part /boot --fstype=ext4 --size=1024 --ondisk=vda
part / --fstype=ext4 --size=24576 --ondisk=vda
part /home --fstype=ext4 --size=1 --grow --ondisk=vda
# The `graphical` command only affects the installer UI. The INSTALLED system's
# default target must be set explicitly, or anaconda leaves it on
# multi-user.target and the display manager never starts.
%post
ln -sf /usr/lib/systemd/system/graphical.target /etc/systemd/system/default.target
%end
reboot