# Fedora-Pop Multi-Variant Build System

## Overview

The Fedora-Pop OSRemix project now supports three high-quality desktop variants, each with complete development, gaming, AI/ML, and multimedia stacks alongside zero-telemetry security hardening.

## Variants

### 1. GNOME Variant (Default)
- **Kickstart**: `kickstart/fedora-pop.ks`
- **ISO Output**: `build/Fedora-Pop-45-GNOME.iso`
- **Desktop**: GNOME 46 with Pop!_OS Cosmic theme
- **Target Users**: General users, professionals, minimalists
- **Key Features**: Clean UI, integrated settings, modern workflows

### 2. KDE Plasma Variant
- **Kickstart**: `kickstart/fedora-pop-kde.ks`
- **ISO Output**: `build/Fedora-Pop-45-KDE.iso`
- **Desktop**: KDE Plasma 6 with Breeze theme
- **Target Users**: Power users, customization enthusiasts, developers
- **Key Features**: Highly customizable, Latte Dock, advanced panel system, Krita integrated

### 3. Cinnamon Variant
- **Kickstart**: `kickstart/fedora-pop-cinnamon.ks`
- **ISO Output**: `build/Fedora-Pop-45-Cinnamon.iso`
- **Desktop**: Cinnamon with Mint themes
- **Target Users**: Traditional desktop users, stability-focused workflows
- **Key Features**: Familiar layout, stable, lightweight, customizable applets

## Common Features (All Variants)

### 🛠️ Development Stack
- **Python**: PyTorch, TensorFlow, CUDA, Jupyter, NumPy, SciPy, Pandas, scikit-learn
- **C/C++**: GCC, Clang, CMake, GDB, LLVM
- **Go**: golang, go-tools
- **Rust**: rust, rust-analyzer, cargo
- **Node.js**: npm, yarn
- **Java**: openjdk, maven, gradle
- **Ruby/Perl/PHP**: Full toolchain
- **IDEs**: VS Code, Vim, Neovim, Emacs, Nano

### 🎮 Gaming & Graphics
- Wine and Proton compatibility layers
- Steam runtime and GPU optimization (mangohud, vkBasalt, gamescope)
- Mesa with full Vulkan support
- NVIDIA GPU drivers with CUDA support

### 🤖 AI/ML Stack
- PyTorch and TensorFlow with CUDA support
- NVIDIA CUDA Toolkit, cuDNN, TensorRT
- Jupyter Notebook and IPython
- Complete scientific computing stack

### 📦 Containerization & Cloud
- Docker, Docker Compose, Podman
- Kubernetes CLI, Helm
- Cloud CLIs (AWS, Google Cloud, Azure)
- Terraform, Buildah, Skopeo

### 🎬 Multimedia & Creative
- Kdenlive (video editing)
- Krita (digital art/painting)
- Audacity (audio editing)
- GIMP, Inkscape (graphics)
- Blender (3D modeling)
- VLC, FFmpeg, OBS Studio

### 🔒 Security & Hardening
- **SELinux**: Enforcing mode (mandatory access control)
- **Firewall**: Enabled by default with SSH allowed
- **Zero Telemetry**: No crash reports, analytics, or tracking
- **Encryption**: GPG, cryptsetup, openssl
- **SSH**: Server and client with hardened defaults
- **Audit**: aide, lynis, audit framework
- **Antivirus**: ClamAV available

### 📊 System Tools
- htop, btop, iotop (system monitoring)
- tuned (performance profiles)
- gparted, baobab (disk management)
- NetworkManager (network configuration)
- Complete archive support (7zip, rar, tar, gzip, xz)

## Building

### Single Variant
```bash
make gnome      # Build GNOME variant
make kde        # Build KDE Plasma variant
make cinnamon   # Build Cinnamon variant
```

### All Variants
```bash
make all        # Build all three variants in sequence
```

### Direct Script
```bash
./scripts/build-on-host.sh gnome    # Host-side entry (handles podman setup)
./scripts/build-in-fedora.sh kde    # Direct container build
./scripts/build-in-fedora.sh cinnamon
```

### Output
- `build/Fedora-Pop-45-GNOME.iso` (~2.1 GB)
- `build/Fedora-Pop-45-KDE.iso` (~2.3 GB)
- `build/Fedora-Pop-45-Cinnamon.iso` (~2.2 GB)

## CI/CD Pipeline

### GitHub Actions Workflow
- **File**: `.github/workflows/build-and-test.yml`
- **Triggers**: Push to master/main/develop, PRs to master/main
- **Strategy**: Matrix build (3 jobs in parallel)
- **Jobs per variant**:
  1. Kickstart syntax validation
  2. ISO build (timeout: 120 minutes)
  3. Comprehensive testing
  4. Checksum generation
  5. Artifact upload

### Security Scanning
- Checks for hardcoded secrets in kickstart files
- Verifies no telemetry services included
- Runs on all variants

### Documentation Checks
- Verifies README, variant docs, and troubleshooting guides exist
- Ensures consistency across variants

## Documentation

### Variant-Specific Docs
- **docs/GNOME-VARIANT.md**: Complete GNOME variant guide
- **docs/KDE-VARIANT.md**: Complete KDE Plasma variant guide
- **docs/CINNAMON-VARIANT.md**: Complete Cinnamon variant guide

### Key Sections per Variant
1. Overview and use cases
2. Desktop environment details
3. Key features and tools
4. Building instructions
5. Installation guide
6. System requirements
7. Included applications
8. Security hardening
9. Customization options
10. Troubleshooting guide
11. Advanced configuration
12. Performance optimization

## Technical Details

### Kickstart Structure
Each `.ks` file contains:
1. **Basic system**: Keyboard, language, timezone, auth, SELinux, firewall
2. **Filesystem**: 12 GB EXT4 partition, squashfs configuration
3. **Repositories**: Fedora, RPMFusion (free and nonfree)
4. **Desktop-specific packages**: GNOME / KDE / Cinnamon environments
5. **Development stack**: 10 tiers of tools and libraries
6. **Security hardening**: Cryptography, monitoring, audit tools
7. **Post-install**: Theme application, Plymouth setup, systemd services

### Build Process
1. Host runs `build-on-host.sh` with variant parameter
2. Script ensures podman is installed
3. Calls `build-in-fedora.sh` with sudo
4. Container-based build:
   - Spins up Fedora 45 container
   - Installs build tools
   - Applies patches for livecd-tools
   - Mounts overlay directory
   - Runs livecd-creator with appropriate kickstart
   - Generates live ISO with dracut
5. Output ISO is test-bootable and installable

### File Sizing
- **GNOME ISO**: ~2.1 GB (compressed squashfs)
- **KDE ISO**: ~2.3 GB (additional Plasma components)
- **Cinnamon ISO**: ~2.2 GB (Cinnamon + Mint components)
- **Build Cache**: ~15-20 GB (dnf package cache, shared across variants)

## Customization & Extension

### Adding New Packages to All Variants
1. Edit the `# ════════════════════` sections in each kickstart
2. Add package name to the `%packages` section
3. Rebuild with `make all`

### Creating Desktop-Specific Customizations
1. Add to respective `.ks` file (e.g., `fedora-pop-kde.ks`)
2. Use `--ignoremissing` for packages not in all repos
3. Test with single variant: `make kde`

### Modifying Themes/Branding
1. Edit overlay files in `overlay/` directory
2. Themes: `overlay/usr/share/*/themes/`
3. Icons: `overlay/usr/share/icons/`
4. Wallpapers: `overlay/usr/share/backgrounds/`
5. Rebuild to include changes

## Makefile Targets

| Target | Purpose |
|--------|---------|
| `make all` | Build all three variants |
| `make gnome` | Build GNOME variant only |
| `make kde` | Build KDE Plasma variant only |
| `make cinnamon` | Build Cinnamon variant only |
| `make qemu_bios` | Boot GNOME ISO in QEMU (BIOS mode) |
| `make qemu_uefi` | Boot GNOME ISO in QEMU (UEFI mode) |
| `make sha256` | Generate SHA256 checksums for all ISOs |
| `make verify` | Run verification tests on all ISOs |
| `make clean` | Remove ISOs (keeps cache) |
| `make distclean` | Remove ISOs and cache |

## System Requirements for Building

- **Host OS**: Pop!_OS, Ubuntu, Fedora (or any Linux with podman)
- **RAM**: 8 GB minimum (16 GB recommended for parallel builds)
- **Disk Space**: 50 GB minimum (20 GB per variant + build cache)
- **CPU**: 4 cores minimum (8+ recommended)
- **Tools**: podman, bash, curl, git

## Installation Requirements

### Minimum (Live USB Testing)
- **RAM**: 2 GB
- **Disk**: N/A (runs from RAM/ISO)
- **Display**: Any resolution

### Installation to Disk
- **RAM**: 4 GB
- **Disk**: 20 GB (12 GB for OS, 8 GB for apps/data)
- **Display**: 1024x768 minimum
- **Boot**: BIOS or UEFI

## First Boot

After installation, each variant automatically:
1. Applies Pop!_OS Cosmic theming
2. Loads security hardening
3. Enables graphical login manager
4. Configures Plymouth boot theme
5. Sets up development tools
6. No manual configuration needed

## Troubleshooting

### Build Issues
- **Container won't start**: Ensure podman is installed with `sudo apt install podman`
- **Loop device error**: Build script uses rootful podman automatically
- **Package not found**: Add `--ignoremissing` to kickstart for optional packages

### ISO Issues
- **Won't boot**: Try different USB boot settings (UEFI vs BIOS)
- **Desktop doesn't load**: Check TTY with Ctrl+Alt+F2
- **Missing packages**: Increase ISO size or remove optional packages

### Installation Issues
- **Anaconda fails**: Check `/var/log/anaconda/` logs
- **Reboot hangs**: Check systemd services with `systemctl status`

## Contributing

To contribute improvements:
1. Fork the repository
2. Create a feature branch
3. Make changes to relevant kickstart files
4. Test locally: `make gnome` (or kde/cinnamon)
5. Submit PR with description of changes

## License

Fedora-Pop Remix maintains the same licenses as Fedora and includes components from:
- Fedora (GPL v2+)
- Pop!_OS (GPL v2+)
- KDE (various FOSS licenses)
- GNOME (various FOSS licenses)
- Cinnamon (GPL v2+)
- Individual package licenses (see respective projects)

## Support & Contact

- **Documentation**: See `docs/` directory
- **Issues**: GitHub issue tracker
- **Discussions**: GitHub Discussions
- **Build Logs**: Check `.github/workflows/` for CI results

## Version History

### Latest (2026-12-06)
- ✅ Added KDE Plasma 6 variant
- ✅ Added Cinnamon desktop variant
- ✅ Updated Makefile for multi-variant builds
- ✅ Enhanced CI/CD pipeline with matrix strategy
- ✅ Created comprehensive variant documentation
- ✅ All three variants share complete dev/gaming/multimedia stacks
- ✅ All variants maintain zero-telemetry security hardening

### Features
- 3 desktop variants (GNOME, KDE, Cinnamon)
- Complete development ecosystem
- Gaming optimization and Proton support
- AI/ML with CUDA support
- Professional multimedia tools
- Enterprise security hardening
- Automated CI/CD builds
- Reproducible from kickstart files
