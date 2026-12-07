# Fedora-Pop — a complete Fedora + Pop!_OS remix

A full OS remake: **Fedora 45 Workstation base** with the **Pop!_OS look and feel** (Adwaita/Fedora theming, Pop layout, wallpapers, fonts, first-run setup). Now available in three desktop variants: **GNOME**, **KDE Plasma**, and **Cinnamon**. Built entirely from kickstart files + filesystem overlays, so every file is reproducible.

## Desktop Variants

Fedora-Pop now offers three desktop environments to match your workflow:

### 🖥️ GNOME Variant (Default)
Modern, clean, and feature-rich. Perfect for productivity and simplicity.
- **Environment**: GNOME 46 with Pop!_OS Cosmic theme
- **Best for**: General users, professionals, minimalists
- **Build**: `make gnome`
- **Docs**: See `docs/GNOME-VARIANT.md`

### 🎨 KDE Plasma Variant
Powerful, customizable, and feature-packed. For power users who want control.
- **Environment**: KDE Plasma 6 with Breeze theme
- **Best for**: Customization enthusiasts, developers, creative professionals
- **Build**: `make kde`
- **Docs**: See `docs/KDE-VARIANT.md`

### 🏗️ Cinnamon Variant
Stable, reliable, and familiar. Traditional desktop with modern features.
- **Environment**: Cinnamon with Mint themes
- **Best for**: Users preferring traditional layout, stability-focused workflows
- **Build**: `make cinnamon`
- **Docs**: See `docs/CINNAMON-VARIANT.md`

## What's inside

```
Fedora-Pop-OSRemix/
├── kickstart/
│   ├── fedora-pop.ks          # GNOME base, packages, user, overlay application
│   ├── fedora-pop-kde.ks      # KDE Plasma variant
│   └── fedora-pop-cinnamon.ks # Cinnamon variant
├── overlay/                   # the "every file" layer copied into the rootfs
│   ├── etc/                   # os-release, hostname, hosts, issue, dconf defaults, skel
│   ├── usr/bin/               # fedora-pop-setup / -theme / -flatpak
│   └── usr/share/             # icons, cursors, wallpapers, sounds, plymouth, themes
├── scripts/
│   ├── build-on-host.sh       # run this [gnome|kde|cinnamon] (installs podman if needed)
│   └── build-in-fedora.sh     # runs livecd-creator inside a Fedora 45 container
├── docs/
│   ├── GNOME-VARIANT.md       # GNOME variant documentation
│   ├── KDE-VARIANT.md         # KDE Plasma variant documentation
│   └── CINNAMON-VARIANT.md    # Cinnamon variant documentation
└── build/                     # output ISOs land here
```

## Build the ISO

### Build a Single Variant

On this Pop!_OS machine (needs ~15 GB free, 1.7 TB available):

```bash
cd ~/Fedora-Pop-OSRemix

# Build GNOME variant (default)
make gnome
# -> build/Fedora-Pop-45-GNOME.iso

# Build KDE Plasma variant
make kde
# -> build/Fedora-Pop-45-KDE.iso

# Build Cinnamon variant
make cinnamon
# -> build/Fedora-Pop-45-Cinnamon.iso
```

### Build All Variants

```bash
cd ~/Fedora-Pop-OSRemix
make all
# -> build/Fedora-Pop-45-GNOME.iso
#    build/Fedora-Pop-45-KDE.iso
#    build/Fedora-Pop-45-Cinnamon.iso
```

The first run pulls the Fedora 45 container image and the package set, so it takes a while. All ISOs are written to `build/`.

### Via Direct Scripts

```bash
# Build a specific variant
./scripts/build-on-host.sh gnome    # or kde, cinnamon
./scripts/build-in-fedora.sh gnome  # or kde, cinnamon (runs inside container)
```

## Install it

1. Flash the ISO to USB: `sudo dd if=build/Fedora-Pop-45-{GNOME|KDE|Cinnamon}.iso of=/dev/sdX bs=4M status=progress`
2. Boot the USB, test the live environment.
3. Click Install to start Anaconda and install to disk.
4. First boot runs `fedora-pop-setup` once (theme, flatpak, fonts), then the desktop comes up in the Fedora-Pop look.

## Shared Features (All Variants)

Every variant includes the complete Fedora-Pop stack:

### 🛠️ Development Stack
- Complete Python, C/C++, Go, Rust, Node.js, Java, Ruby, Perl, PHP toolchains
- PyTorch, TensorFlow, CUDA support for AI/ML
- Docker, Podman, Kubernetes for containerization
- VS Code, Git, GitHub CLI, and advanced development tools

### 🎮 Gaming & Graphics
- Wine and Proton compatibility layers
- Steam runtime and GPU optimization tools
- Full Vulkan and OpenGL support
- Blender, Krita, GIMP for graphics

### 🎬 Multimedia
- Kdenlive for video editing
- Audacity for audio editing
- VLC, FFmpeg, OBS Studio
- Professional creative tools

### 🔒 Security
- SELinux in enforcing mode
- Firewall enabled by default
- Zero telemetry hardening
- SSH, GPG, encryption tools

## How the "new OS" is defined

- **Base**: Fedora 45 Workstation (`@^workstation-product-environment` or variant-specific group).
- **Look**: Fedora/GNOME/KDE/Cinnamon defaults + Pop!_OS theming, day/night wallpapers, standardized fonts, `fedora-pop` plymouth.
- **Apps**: Desktop core + COSMIC (Pop's desktop apps) + comprehensive development/gaming/multimedia stack.
- **Defaults**: System dconf/kconfig via overlay, seeded into `/etc/skel` and the `pop` user.
- **First run**: `fedora-pop-setup.service` (oneshot) finalizes per-user state.

## Cosmic Pop + ChatGPT Linux app compatibility

Compatibility pack for running the upstream **ChatGPT desktop app for Linux** on **Pop!_OS COSMIC**. See documentation for details:

- `docs/CHATGPT-LINUX-POP-COSMIC-COMPATIBILITY.md`
- `scripts/chatgpt-linux-pop-cosmic-check.sh` — read-only diagnostic
- `scripts/install-chatgpt-linux-pop-cosmic.sh` — dry-run by default; `--install` to install

This Fedora-based remix is **not** Pop!_OS COSMIC; on it use the Fedora `.rpm` or our scripts.

## Notes / limits

- Building a Fedora ISO requires the Fedora toolchain (`livecd-creator`, `lorax`, `rpm`, `dnf`) which is **not** on Pop!_OS, hence the container build.
- The overlay is applied by the kickstart `%post` from `/run/install/repo/overlay`.
- Desktop live sessions use a passwordless auto-login; normal Anaconda installs ask the user to create an account.
- The fixed-password automated installer is test-only and excluded from normal builds. Include it only for local testing with `FEDORA_POP_INCLUDE_TEST_AUTOINSTALL=1 make gnome`; never distribute that ISO.
- The LTS kickstart still has a dev-only password hash and is excluded from tagged releases.

## Verified builds

| Build | Type | Note |
|---|---|---|
| Fedora-Pop-45-GNOME.iso | GNOME variant | Default, most tested |
| Fedora-Pop-45-KDE.iso | KDE Plasma variant | Full KDE 6 support |
| Fedora-Pop-45-Cinnamon.iso | Cinnamon variant | Stable, traditional layout |

Build from scratch with rootful podman:

```bash
make all                              # all three variants
# or: sudo bash scripts/build-in-fedora.sh gnome
```

UEFI boots GRUB → `Start Fedora Pop`; all variants supported.

## License

Original project code and documentation are licensed under GPL-3.0-only; see
[LICENSE](LICENSE). Fedora, Pop!_OS, and third-party packages or assets retain
their respective trademarks and licenses.
