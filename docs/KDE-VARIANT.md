# Fedora-Pop KDE Plasma Variant

## Overview

The **KDE Plasma variant** brings the powerful and customizable KDE Plasma 6 desktop to Fedora-Pop. It combines cutting-edge features, an elegant interface, and seamless integration with modern Linux workflows. Perfect for power users who value customization and productivity.

## Desktop Environment

- **KDE Plasma 6** with sophisticated visual design
- **Dolphin** file manager with advanced features
- **Konsole** terminal emulator with powerful capabilities
- **Kate** advanced text editor and IDE support
- **Krita** integrated digital art tools
- **Latte Dock** for customizable panel/dock experience
- **KDE Applications** suite for complete desktop ecosystem

## Key Features

### 🎨 Look & Feel
- Breeze dark and light themes
- Customizable window decorations and panels
- Multiple workspace and desktop management
- System tray and notification widgets
- Plasma weather and system monitor widgets
- Latte Dock with pre-configured profiles
- Papirus icons for consistency with other Linux systems

### 🛠️ Development Stack
- Complete Python development ecosystem (PyTorch, TensorFlow, CUDA support)
- Full C/C++ toolchain (GCC, Clang, CMake, GDB)
- KDevelop IDE with Python support
- Go, Rust, Node.js, Java, Ruby, Perl, PHP development tools
- VS Code with enhanced extensions
- Git, GitHub CLI, and version control tools

### 🎮 Gaming
- Wine and Proton compatibility layers
- Steam runtime for gaming support
- Mesa with Vulkan support
- GPU optimization tools (mangohud, vkBasalt, gamescope)
- Excellent OpenGL and Vulkan support

### 🤖 AI/ML
- PyTorch and TensorFlow with CUDA support
- Jupyter Notebook and IPython
- NVIDIA CUDA Toolkit with cuDNN
- TensorRT for model optimization
- Powerful terminal with enhanced capabilities for research

### 📦 Containerization
- Docker and Docker Compose
- Podman for rootless containers
- Kubernetes CLI and Helm
- Cloud tools (AWS CLI, Google Cloud CLI, Azure CLI)
- Terraform for infrastructure management

### 🎬 Multimedia & Creative
- Kdenlive for professional video editing
- Krita for digital painting and art
- VLC, FFmpeg, OBS Studio
- Audacity for audio editing
- GIMP and Inkscape for image editing
- Blender for 3D modeling
- DigiKam for photo management

### 🎵 Audio & System
- PipeWire with PulseAudio compatibility
- Powerful audio configuration tools
- System monitor and task manager widgets
- Advanced network manager integration

### 🔒 Security
- SELinux in enforcing mode
- Firewall enabled by default
- Zero telemetry hardening
- SSH, GPG, and encryption tools
- KWallet for secure credential storage
- Network monitoring tools

## Building the KDE Variant

### Quick Start

```bash
# Build KDE Plasma variant
make kde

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
./scripts/build-on-host.sh kde

# In a Fedora 45 container
./scripts/build-in-fedora.sh kde
```

## Installation

The KDE variant is a live ISO with an integrated Anaconda installer:

1. **Boot the ISO** from USB or DVD
2. **Live Desktop** - Explore KDE Plasma without installing
3. **Right-click Install** - Start the Anaconda installer
4. **Follow prompts** - Choose disk, timezone, user credentials
5. **Reboot** - Boot into your installed KDE system

### System Requirements

- **Minimum RAM**: 4 GB (2 GB for live environment)
- **Minimum Disk**: 20 GB (12 GB for ISO build, more for installed system)
- **CPU**: Any x86_64 processor with SSE2 support
- **UEFI or BIOS** boot support
- **Display**: Works best with modern graphics (1920x1080+)

## Included Applications

### Core KDE Applications
- **Dolphin**: Advanced file manager with preview and inline editing
- **Konsole**: Feature-rich terminal with profiles and color schemes
- **Kate**: Powerful text editor and IDE support
- **Krita**: Professional digital art and painting tool
- **Kdenlive**: Complete non-linear video editor
- **Okular**: Universal document viewer (PDF, PS, EPUB, etc.)
- **Gwenview**: Fast image viewer and organizer
- **Spectacle**: Screenshot and annotation tool

### Development
- Multiple editors (VS Code, Vim, Neovim, Emacs, Nano, Kate)
- **KDevelop**: Full-featured IDE with Python support
- Build tools (Make, CMake, Autoconf, Automake)
- Documentation generators (Doxygen, Sphinx, Graphviz)

### System & Utilities
- **System Settings**: Comprehensive system configuration
- **Partition Manager**: Advanced disk and partition management
- **K3b**: CD/DVD burning utility
- **Ark**: Archive manager (7zip, zip, rar, tar, gzip)
- **Baobab**: Disk usage analyzer

### Productivity & Organization
- KOrganizer for calendar and scheduling
- Kontact for email and PIM management
- KGpg for encryption/decryption

## Customization

KDE Plasma is incredibly customizable. After installation, explore:

```bash
# Open System Settings
systemsettings5

# Configure keyboard shortcuts
# Settings > Shortcuts

# Customize panels and widgets
# Right-click on panel > Edit Panel

# Install additional widgets
# Right-click on desktop > Enter Edit Mode
```

### Popular Customizations

1. **Multi-monitor setup**: System Settings > Display and Monitor
2. **Activities and Virtual Desktops**: System Settings > Workspace > Virtual Desktops
3. **Window Decoration**: System Settings > Appearance > Window Decorations
4. **Color Schemes**: System Settings > Appearance > Colors
5. **Fonts**: System Settings > Appearance > Fonts

## Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `Alt+F2` | Application launcher (krunner) |
| `Super` | Activity overview |
| `Ctrl+Alt+T` | Open terminal |
| `Super+D` | Show desktop |
| `Super+M` | Minimize all windows |
| `Ctrl+Alt+Esc` | Kill window |

## Security & Hardening

The KDE variant includes enterprise-grade security:

- **SELinux**: Enforcing mode for mandatory access control
- **Firewall**: Enabled with SSH access allowed
- **Zero Telemetry**: No crash reports, usage analytics, or tracking
- **KWallet**: Encrypted credential storage
- **SSH Server**: Built-in SSH support for remote access
- **Automatic Updates**: Enabled for security patches

## Performance Optimization

KDE Plasma 6 is optimized for modern hardware:

- **Wayland support**: Modern display protocol for better performance
- **Power profiles**: Battery optimization available
- **GPU acceleration**: Full 3D acceleration support
- **System tuning**: Pre-installed tools for performance tweaking

Enable Wayland at login:
1. Click your username on SDDM login screen
2. Select "KDE Plasma (Wayland)" from the session menu
3. Enter your password to log in

## Troubleshooting

### Desktop Not Loading
- Press `Ctrl+Alt+F2` to access TTY
- Login and check: `journalctl -xe`
- Restart Plasma: `kquitapp5 plasmashell && kstart5 plasmashell`

### GPU Issues
- NVIDIA: Ensure drivers are installed correctly
- AMD: Mesa drivers should work automatically
- Intel: Use GEM acceleration (usually default)

### Panel or Widget Issues
- Right-click on panel and select "Edit Panel"
- Remove problematic widgets
- Restart Plasma or reboot

### Performance
- Use Wayland for better modern GPU support
- Check resource usage with KSysGuard
- Disable unnecessary visual effects in System Settings

## Advanced Configuration

### dconf Configuration
Access KDE's configuration database:

```bash
# View settings
kreadconfig5 --file ~/.config/plasmarc

# Modify settings
kwriteconfig5 --file ~/.config/plasmarc --group Desktop --key showDesktopIconsForExternalDrives true
```

### Custom Shortcuts
1. Open System Settings
2. Navigate to Shortcuts > Custom Shortcuts
3. Click "New" and define your shortcut

## Contributing

Found issues or want to contribute? See the main repository for contribution guidelines.

## Support

- **Documentation**: Check `docs/TROUBLESHOOTING.md`
- **KDE Official**: https://kde.org/
- **Issues**: Report at the GitHub issue tracker
- **Discussion**: Use GitHub Discussions for general questions

## License

Fedora-Pop Remix maintains the same licenses as Fedora and KDE.
