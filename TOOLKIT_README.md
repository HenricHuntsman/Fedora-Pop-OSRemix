# Fedora-Pop Developer Toolkit - README

## 🚀 Overview

The Fedora-Pop Developer Toolkit is a comprehensive suite of command-line utilities designed to streamline system administration, development workflows, and power-user operations. It provides advanced capabilities for system monitoring, performance optimization, development environment management, automated testing, and system recovery.

## ✨ Features

### 🛠️ **Core Toolkit (fedora-pop)**
- **System Status** - Comprehensive system information
- **Performance Benchmarking** - CPU, memory, disk, and network tests
- **Security Auditing** - Full security posture verification
- **Performance Optimization** - Tuning for different workloads
- **System Monitoring** - Interactive system resource monitoring
- **Hardware Detection** - Detailed hardware inventory
- **Update Management** - Check and install updates
- **Application Profiling** - Performance profiling with perf
- **Cloud Deployment** - Helper tools for cloud platforms

### 👨‍💻 **Development Environment Manager**
- Isolated Python virtual environments
- Go workspace management
- Rust toolchain configuration
- Node.js environment setup
- Docker network creation
- Database container orchestration
- Project scaffolding and templates

### 🔧 **System Recovery Toolkit**
- Boot into recovery mode
- GRUB repair and restoration
- SELinux label restoration
- Configuration restoration
- Package database repair
- Filesystem checking and repair
- Network configuration reset
- File permission restoration
- System integrity verification

### 📸 **System Snapshots & Rollback**
- Create system snapshots
- List and browse snapshots
- Rollback to previous states
- Incremental backup support
- Automatic snapshot scheduling
- File restoration from snapshots
- Snapshot mounting and browsing

### ⚙️ **Performance Tuning Profiles**
- **Gaming** - Ultra-low latency, maximum performance
- **Development** - Balanced, fast compilation
- **AI/ML** - GPU optimization, memory tuning
- **Server** - High throughput, efficiency
- **Power-Saving** - Battery optimization
- **Headless** - Minimal services

### ✅ **Automated Testing Framework**
- Quick system validation
- Full test suite
- Performance regression testing
- Security posture verification
- Hardware compatibility checks
- Application functionality tests
- Boot process validation
- Network configuration testing
- Storage and filesystem testing

### 🔍 **Advanced Terminal Utilities**
- `fp-search` - Fast package search with caching
- `fp-install` - Smart package installer
- `fp-benchmark` - Comprehensive benchmarking
- Bash aliases and functions
- Shell completion support

## 📦 Installation

The toolkit is built into Fedora-Pop OSRemix. All commands are available immediately:

```bash
# Main toolkit
fedora-pop [command] [options]

# Utility tools
fp-search [options] query
fp-install [options] packages...
fp-benchmark [benchmark] [options]
```

## 🎯 Quick Start

### Check System Status
```bash
fedora-pop status
```

### Run Security Audit
```bash
fedora-pop security-check
```

### Performance Benchmarking
```bash
# Quick check
fp-benchmark quick

# Full suite
fedora-pop benchmark

# CPU specific
fp-benchmark cpu
```

### Create Dev Environment
```bash
# Python project
fedora-pop dev-env create --name myapp --type python --version 3.11

# Go project
fedora-pop dev-env golang --name goapp --version 1.21
```

### System Snapshot
```bash
# Before updates
fedora-pop snapshot create --tag pre-update

# List snapshots
fedora-pop snapshot list

# Rollback if needed
fedora-pop snapshot rollback --name snapshot-20261206-143022
```

## 📋 Command Categories

### System Operations
```bash
fedora-pop status              # System information
fedora-pop hardware-info       # Hardware details
fedora-pop monitor             # System monitor
fedora-pop update-check        # Available updates
```

### Performance & Optimization
```bash
fedora-pop benchmark           # Run benchmarks
fedora-pop optimize            # Apply optimizations
fedora-pop tuning              # Manage tuning profiles
fp-benchmark                   # Comprehensive benchmarking
```

### Security & Maintenance
```bash
fedora-pop security-check      # Security audit
fedora-pop recovery            # System recovery tools
fedora-pop snapshot            # Snapshots and rollback
```

### Development
```bash
fedora-pop dev-env             # Development environments
fedora-pop profile             # Application profiling
fedora-pop test-system         # System testing
```

### Package Management
```bash
fp-search                      # Fast package search
fp-install                     # Smart installation
fedora-pop update-check        # Update checking
```

## 🎮 Use Cases

### Pre-Update Workflow
```bash
# 1. Create snapshot
fedora-pop snapshot create --tag pre-update

# 2. Run tests
fedora-pop test-system full

# 3. Perform update
sudo dnf upgrade -y

# 4. Verify
fedora-pop test-system quick
```

### Development Setup
```bash
# 1. Create environment
fedora-pop dev-env create --name project --type python

# 2. Activate
source .devenv/projects/project/activate.sh

# 3. Apply tuning
fedora-pop tuning apply --profile development

# 4. Install tools
fp-install gcc make python3-devel
```

### System Recovery
```bash
# 1. Boot to recovery
fedora-pop recovery boot-recovery

# 2. Verify system
fedora-pop recovery verify-system

# 3. Repair issues
fedora-pop recovery permissions-fix
fedora-pop recovery selinux-restore

# 4. Fix packages
fedora-pop recovery fix-packages
```

### Performance Gaming
```bash
# 1. Apply gaming profile
fedora-pop tuning apply --profile gaming

# 2. Verify settings
fedora-pop tuning verify

# 3. Launch game
# Your game...

# 4. Restore after
fedora-pop tuning apply --profile balanced
```

## 🔧 Configuration

### Environment Variables
```bash
export SNAPSHOT_DIR=/var/snapshots
export DEV_HOME=.devenv
export TUNING_DIR=/etc/tuned/profiles
export TEST_RESULTS_DIR=.test-results
```

### Shell Integration
Add to `~/.bashrc`:
```bash
source /etc/profile.d/fedora-pop-tools.sh
```

This provides:
- Quick aliases (`fp-status`, `fp-bench`, etc.)
- Helper functions (`fp-diagnose`, `fp-new-project`, etc.)
- Bash completion

## 📚 Directory Structure

```
Fedora-Pop OSRemix/
├── overlay/
│   ├── usr/bin/
│   │   ├── fedora-pop              # Main toolkit
│   │   ├── fedora-pop-dev-env      # Dev environment manager
│   │   ├── fedora-pop-recovery     # Recovery tools
│   │   ├── fedora-pop-snapshot     # Snapshot manager
│   │   ├── fedora-pop-test         # Testing framework
│   │   ├── fedora-pop-tuning       # Tuning profiles
│   │   ├── fp-search               # Package search
│   │   ├── fp-install              # Package installer
│   │   └── fp-benchmark            # Benchmarking
│   ├── etc/
│   │   ├── profile.d/
│   │   │   └── fedora-pop-tools.sh # Shell integration
│   │   └── tuned/profiles/
│   │       ├── gaming/
│   │       ├── development/
│   │       ├── ai-ml/
│   │       ├── server/
│   │       ├── power-saving/
│   │       └── headless/
└── DEVELOPER_TOOLKIT_GUIDE.md      # Comprehensive guide
```

## 🎯 Key Benefits

✅ **Unified Interface** - Single command for system operations  
✅ **Easy Development** - Quick environment setup  
✅ **System Recovery** - Comprehensive repair tools  
✅ **Performance** - Optimized profiles and tuning  
✅ **Testing** - Automated validation and benchmarking  
✅ **Snapshots** - Easy rollback capability  
✅ **Power Users** - Advanced terminal utilities  
✅ **Well Documented** - Extensive guides and help  

## 🔐 Security

- All privileged operations require explicit `sudo`
- Recovery tools include verification and safety checks
- SELinux support for hardened systems
- Secure snapshot encryption support
- Audit logging for system changes

## 🐛 Troubleshooting

### Commands Not Found
```bash
# Ensure toolkit is in PATH
which fedora-pop  # Should be /usr/bin/fedora-pop
```

### Permission Denied
```bash
# Some commands need root
sudo fedora-pop recovery fix-packages
```

### Cache Issues
```bash
# Refresh package cache
fp-search --refresh
```

## 📖 Documentation

For detailed documentation, see:
- `DEVELOPER_TOOLKIT_GUIDE.md` - Comprehensive guide
- `fedora-pop --help` - Main help
- `fedora-pop [command] --help` - Command-specific help

## 🤝 Contributing

This toolkit is part of Fedora-Pop OSRemix. Contributions welcome!

## 📄 License

Fedora-Pop Developer Toolkit  
Distributed under GPL v3  
Part of Fedora-Pop OSRemix Project

## 📞 Support

For issues and support:
- Check the comprehensive guide: `DEVELOPER_TOOLKIT_GUIDE.md`
- Run `fedora-pop --help` for available commands
- Use `fedora-pop recovery verify-system` for system health

---

**Version**: 2.0.0  
**Last Updated**: December 2026  
**Status**: Production Ready ✅
