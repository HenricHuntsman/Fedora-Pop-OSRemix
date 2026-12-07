# Fedora-Pop GNOME Variant

## Overview

The **GNOME variant** is the default and original Fedora-Pop Remix configuration. It combines Fedora 45 with GNOME 46 desktop environment and Pop!_OS styling for a modern, clean, and productive desktop experience.

## Desktop Environment

- **GNOME Shell 46** with Pop!_OS Cosmic aesthetic
- **GNOME Control Center** for unified settings management
- **GNOME Terminal** as the default terminal emulator
- **Pop!_OS Cosmic** theme for consistent look and feel
- **Cosmic Panel** for simplified panel management
- **Cosmic App Library** for organized application discovery

## Key Features

### 🎨 Look & Feel
- Adwaita icon and cursor themes
- Papirus icon pack for consistency
- Pop!_OS Cosmic desktop theme
- Beautiful GNOME backgrounds
- Smooth GTK integration

### 🛠️ Development Stack
- Complete Python development ecosystem (PyTorch, TensorFlow, CUDA support)
- Full C/C++ toolchain (GCC, Clang, CMake, GDB)
- Go, Rust, Node.js, Java, Ruby, Perl, PHP development tools
- VS Code with enhanced extensions
- Git, GitHub CLI, and version control tools

### 🎮 Gaming
- Wine and Proton compatibility layers
- Steam runtime for gaming support
- Mesa with Vulkan support
- GPU optimization tools (mangohud, vkBasalt, gamescope)

### 🤖 AI/ML
- PyTorch and TensorFlow with CUDA support
- Jupyter Notebook and IPython
- NVIDIA CUDA Toolkit with cuDNN
- TensorRT for model optimization

### 📦 Containerization
- Docker and Docker Compose
- Podman for rootless containers
- Kubernetes CLI and Helm
- Cloud tools (AWS CLI, Google Cloud CLI, Azure CLI)

### 🎬 Multimedia
- VLC, FFmpeg, OBS Studio
- Audacity for audio editing
- Krita for digital art
- GIMP and Inkscape for image editing
- Blender for 3D modeling
- Kdenlive for video editing

### 🔒 Security
- SELinux in enforcing mode
- Firewall enabled by default
- Zero telemetry hardening
- SSH, GPG, and encryption tools
- Network monitoring and analysis tools

## Building the GNOME Variant

### Quick Start

```bash
# Build GNOME variant (default)
make gnome

# Or build all variants at once
make all

# Boot in QEMU (BIOS mode)
make qemu_bios

# Boot in QEMU (UEFI mode)
make qemu_uefi
```

### Build Script Options

```bash
# Using the build script directly
./scripts/build-on-host.sh gnome

# In a Fedora 45 container
./scripts/build-in-fedora.sh gnome
```

## Installation

The GNOME variant is a live ISO with an integrated Anaconda installer:

1. **Boot the ISO** from USB or DVD
2. **Live Desktop** - Test everything without installing
3. **Click Install** - Start the Anaconda installer
4. **Follow prompts** - Choose disk, timezone, user credentials
5. **Reboot** - Boot into your installed system

### System Requirements

- **Minimum RAM**: 4 GB (2 GB for live environment)
- **Minimum Disk**: 20 GB (12 GB for ISO build, more for installed system)
- **CPU**: Any x86_64 processor with SSE2 support
- **UEFI or BIOS** boot support

## Included Applications

### System Tools
- Nautilus file manager
- GNOME Software for package management
- GNOME Disks for disk management
- GNOME System Monitor
- GNOME Tweaks for advanced customization

### Internet & Communication
- NetworkManager
- Bluetooth tools
- SSH server and client

### Productivity
- GNOME Calculator
- GNOME Calendar
- GNOME Contacts
- GNOME Clocks
- File compression (file-roller, p7zip, unrar)

### Development
- Multiple editors (VS Code, Vim, Neovim, Emacs, Nano)
- Build tools (Make, CMake, Autoconf, Automake)
- Documentation generators (Doxygen, Sphinx, Graphviz)

## Security & Hardening

The GNOME variant includes enterprise-grade security:

- **SELinux**: Enforcing mode for mandatory access control
- **Firewall**: Enabled with SSH access allowed
- **Zero Telemetry**: No crash reports, usage analytics, or tracking
- **Automatic Updates**: Enabled for security patches
- **Encrypted Credentials**: SHA-512 password hashing with shadow
- **SSH Hardening**: Secure password authentication and key support

## Troubleshooting

### Issues with Live Environment
- If the desktop doesn't load, switch to TTY with `Ctrl+Alt+F2`
- Check logs with `journalctl -xe`
- Use safe graphics mode if available

### GPU Issues
- Ensure NVIDIA drivers are properly installed on NVIDIA systems
- For AMD systems, Mesa drivers should work automatically
- Use `glxinfo` to verify 3D acceleration

### Performance
- Enable `Night Light` to reduce blue light
- Use power profiles for battery optimization
- Check resource usage with GNOME System Monitor

### Crashes or Warnings
- File issues at the GitHub repository
- Include system logs: `journalctl -b > log.txt`
- Mention your hardware and what triggered the issue

## Configuration

After installation, customize your GNOME experience:

```bash
# Access GNOME Settings
gnome-control-center

# Advanced customization
gnome-tweaks

# View available extensions
gnome-extensions-app

# Configure keyboard shortcuts
gsettings list-schemas | grep org.gnome.desktop
```

## First Run

The GNOME variant automatically:
1. Sets up the Pop!_OS Cosmic theme
2. Applies security hardening
3. Enables the graphical login manager
4. Creates the default user account

No additional configuration is required—just boot and start working.

## Contributing

Found issues or want to contribute? See the main repository for contribution guidelines.

## Support

- **Documentation**: Check `docs/TROUBLESHOOTING.md`
- **Issues**: Report at the GitHub issue tracker
- **Discussion**: Use GitHub Discussions for general questions

## License

Fedora-Pop Remix maintains the same licenses as Fedora and includes components from Pop!_OS.
