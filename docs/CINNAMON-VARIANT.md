# Fedora-Pop Cinnamon Variant

## Overview

The **Cinnamon variant** provides a stable, reliable, and feature-rich desktop experience through Cinnamon, a mature desktop environment based on GNOME technologies. It's perfect for users who want a traditional desktop with modern features, familiarity, and excellent stability.

## Desktop Environment

- **Cinnamon Desktop Environment** with traditional layout
- **Nemo** file manager with advanced features and flexibility
- **Mint Themes** for a cohesive, polished look
- **Cinnamon Control Center** for unified settings management
- **Muffin** window manager for smooth window management
- **System Monitor** applet with real-time statistics
- **Customizable panels** and applets for productivity

## Key Features

### 🎨 Look & Feel
- Mint-X and Mint-Y icon themes
- Traditional bottom panel with customizable applets
- Customizable desktop icons and background
- Smooth and responsive window animations
- System tray integration
- Beautiful Cinnamon desktop backgrounds

### 🛠️ Development Stack
- Complete Python development ecosystem (PyTorch, TensorFlow, CUDA support)
- Full C/C++ toolchain (GCC, Clang, CMake, GDB)
- Go, Rust, Node.js, Java, Ruby, Perl, PHP development tools
- VS Code with enhanced extensions
- Git, GitHub CLI, and version control tools
- Multiple text editors and IDEs

### 🎮 Gaming
- Wine and Proton compatibility layers
- Steam runtime for gaming support
- Mesa with Vulkan support
- GPU optimization tools (mangohud, vkBasalt, gamescope)
- Excellent OpenGL and Vulkan support
- Full DirectX support through Wine/Proton

### 🤖 AI/ML
- PyTorch and TensorFlow with CUDA support
- Jupyter Notebook and IPython
- NVIDIA CUDA Toolkit with cuDNN
- TensorRT for model optimization
- Complete scientific computing stack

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
- Pix (image viewer) for lightweight photo viewing

### 🔒 Security
- SELinux in enforcing mode
- Firewall enabled by default
- Zero telemetry hardening
- SSH, GPG, and encryption tools
- Network monitoring and analysis tools
- Secure credential storage

## Building the Cinnamon Variant

### Quick Start

```bash
# Build Cinnamon variant
make cinnamon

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
./scripts/build-on-host.sh cinnamon

# In a Fedora 45 container
./scripts/build-in-fedora.sh cinnamon
```

## Installation

The Cinnamon variant is a live ISO with an integrated Anaconda installer:

1. **Boot the ISO** from USB or DVD
2. **Live Desktop** - Test everything without installing
3. **Click Install** - Start the Anaconda installer
4. **Follow prompts** - Choose disk, timezone, user credentials
5. **Reboot** - Boot into your installed Cinnamon system

### System Requirements

- **Minimum RAM**: 4 GB (2 GB for live environment)
- **Minimum Disk**: 20 GB (12 GB for ISO build, more for installed system)
- **CPU**: Any x86_64 processor with SSE2 support
- **UEFI or BIOS** boot support
- **Display**: Works with any resolution, optimized for 1920x1080+

## Included Applications

### Core Cinnamon Applications
- **Nemo**: Advanced file manager with preview and inline editing
- **Xed**: Lightweight but capable text editor
- **Pix**: Lightweight image viewer and organizer
- **Warpinator**: Easy file sharing between devices
- **Cinnamon Settings**: Comprehensive system configuration

### System Utilities
- **System Monitor**: Real-time CPU, memory, and disk monitoring
- **Disk Management**: Partition and disk management tools
- **Baobab**: Disk usage analyzer
- **Network Manager**: Advanced network configuration
- **GParted**: Powerful partition editor

### Internet & Communication
- NetworkManager with applet
- Bluetooth tools and integration
- SSH server and client
- OpenSSH for secure remote access

### Development
- Multiple editors (VS Code, Vim, Neovim, Emacs, Nano, Xed)
- Build tools (Make, CMake, Autoconf, Automake)
- Documentation generators (Doxygen, Sphinx, Graphviz)
- Git with enhanced tooling

### Multimedia
- VLC media player
- FFmpeg for audio/video processing
- Audacity for audio editing
- Krita and GIMP for graphics
- Blender for 3D modeling

## Customization

Cinnamon offers excellent customization options. After installation:

```bash
# Open Cinnamon Settings
cinnamon-settings

# Configure themes and appearance
# Settings > Themes

# Customize panels and applets
# Right-click on panel > Modify Panel
```

### Popular Customizations

1. **Panel Applets**: Right-click panel > Add Applets
   - System Monitor
   - Weather widget
   - Quick notes
   - CPU/Memory meter

2. **Desktop Themes**: Settings > Themes
   - Choose from Mint themes
   - Mix and match icon themes

3. **Window Decorations**: Settings > Windows
   - Choose window styles
   - Configure window behavior

4. **Keyboard Shortcuts**: Settings > Keyboard > Shortcuts
   - Customize hotkeys
   - Create custom shortcuts

5. **Virtual Desktops**: Settings > Workspaces
   - Configure workspace count
   - Set up desktop switching

## Panel and Applets

The default Cinnamon configuration includes:

| Applet | Function |
|--------|----------|
| Menu | Application launcher and system menu |
| System Monitor | CPU, memory, and disk usage display |
| Clock | Time and date with calendar |
| System Tray | Notification area and status icons |
| Sound | Audio volume and device control |
| Power | Battery status and power settings |
| Network | Network connection management |
| Bluetooth | Bluetooth device management |

Add more applets from the right-click panel menu.

## Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `Super` | Show Activities/Desktop |
| `Super+T` | Open terminal |
| `Super+E` | File manager |
| `Alt+F2` | Run dialog |
| `Ctrl+Alt+D` | Show desktop |
| `Ctrl+Alt+T` | Alternative terminal shortcut |
| `Super+Tab` | Window switcher |

## Security & Hardening

The Cinnamon variant includes enterprise-grade security:

- **SELinux**: Enforcing mode for mandatory access control
- **Firewall**: Enabled with SSH access allowed
- **Zero Telemetry**: No crash reports, usage analytics, or tracking
- **Automatic Updates**: Enabled for security patches
- **Encrypted Credentials**: SHA-512 password hashing with shadow
- **SSH Hardening**: Secure password authentication and key support

## Performance Optimization

Cinnamon is optimized for responsiveness and low resource usage:

- **Lightweight**: Faster than many modern desktops
- **System tuning**: Pre-installed performance optimization tools
- **Power profiles**: Battery optimization available
- **Low CPU usage**: Minimal background processes

Optimize further:
1. Settings > Power > Power Saving Options
2. Disable visual effects if not needed
3. Use lightweight alternative apps

## Troubleshooting

### Desktop Not Loading
- Press `Ctrl+Alt+F2` to access TTY
- Login and check: `journalctl -xe`
- Restart Cinnamon: `nohup cinnamon --replace &`

### Panel Issues
- Right-click panel > Edit Panel
- Remove problematic applets
- Restart or reboot

### Application Launcher
- If menu doesn't work, restart: `cinnamon --replace`
- Check terminal for errors: `cinnamon 2>&1`

### GPU Issues
- NVIDIA: Ensure drivers installed correctly
- AMD: Mesa drivers should work automatically
- Intel: Use GEM acceleration (usually default)

### Performance
- Monitor with System Monitor applet
- Reduce visual effects in Settings
- Check background processes
- Use lightweight alternatives for heavy apps

## Advanced Configuration

### dconf Settings
Access Cinnamon's configuration:

```bash
# List Cinnamon schemas
gsettings list-schemas | grep cinnamon

# View specific setting
gsettings get org.cinnamon enabled-applets

# Modify settings
gsettings set org.cinnamon desktop-effects-style 'off'
```

### Custom Themes
Create or modify themes in:
- `~/.local/share/cinnamon/themes/`
- System themes: `/usr/share/cinnamon/themes/`

### Custom Applets
Develop custom applets or install from:
- Cinnamon Applets (via settings)
- Arch User Repository (AUR)
- GitHub repositories

## First Run

The Cinnamon variant automatically:
1. Sets up the Mint theme for consistency
2. Applies security hardening
3. Enables the LightDM login manager
4. Creates the default user account
5. Configures the default panel and applets

No additional configuration required—just boot and start working.

## Contributing

Found issues or want to contribute? See the main repository for contribution guidelines.

## Support

- **Documentation**: Check `docs/TROUBLESHOOTING.md`
- **Cinnamon Official**: https://projects.linuxmint.com/cinnamon/
- **Issues**: Report at the GitHub issue tracker
- **Discussion**: Use GitHub Discussions for general questions

## License

Fedora-Pop Remix maintains the same licenses as Fedora and Cinnamon.
