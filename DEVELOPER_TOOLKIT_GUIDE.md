# Fedora-Pop Developer Toolkit - Comprehensive Guide

## Overview

The Fedora-Pop Developer Toolkit is a collection of advanced command-line utilities designed to streamline system administration, development, and power-user operations. It includes tools for system monitoring, performance optimization, development environment management, and comprehensive testing.

## Installation

The toolkit is installed as part of Fedora-Pop. All tools are available in `/usr/bin/` and can be invoked directly:

```bash
fedora-pop [command] [options]
fp-search, fp-install, fp-benchmark  # Utility commands
```

## Main Command: fedora-pop

The primary entry point for all toolkit features.

### Quick Start

```bash
# Show system status
fedora-pop status

# Check for security issues
fedora-pop security-check

# Run benchmarks
fedora-pop benchmark

# Launch system monitor
fedora-pop monitor
```

### Available Commands

#### 1. System Status & Monitoring

```bash
# Display system information
fedora-pop status

# Launch interactive monitor (htop/top)
fedora-pop monitor

# Check hardware configuration
fedora-pop hardware-info
```

Output includes:
- CPU, memory, and disk information
- Network interfaces and connectivity
- System uptime and load average
- Active services

#### 2. Performance Benchmarks

```bash
# Run standard benchmarks
fedora-pop benchmark

# Full benchmark suite
fedora-pop benchmark --mode full
```

Benchmarks:
- CPU performance
- Memory bandwidth
- Disk I/O throughput
- System responsiveness

#### 3. Security Auditing

```bash
# Full security audit
fedora-pop security-check

# Generate report
fedora-pop security-check --report
```

Checks:
- SELinux status
- Firewall configuration
- Failed login attempts
- Open ports
- File permissions
- System updates

#### 4. Performance Optimization

```bash
# Apply optimization profile
fedora-pop optimize --profile development

# Available profiles: development, gaming, power-saving, balanced
```

#### 5. System Updates

```bash
# Check for available updates
fedora-pop update-check

# Shows number and list of available updates
```

#### 6. Application Profiling

```bash
# Profile an application
fedora-pop profile /path/to/application [args]

# Results saved to /tmp/perf.data
# View with: perf report
```

## Development Environment Manager

Create and manage isolated development environments for different projects.

```bash
fedora-pop dev-env [command] [options]
```

### Project Setup

```bash
# Initialize development environment
fedora-pop dev-env init --type python

# Create new project
fedora-pop dev-env create --name myapp --type python --version 3.11

# List environments
fedora-pop dev-env list
```

### Language-Specific Environments

#### Python

```bash
fedora-pop dev-env python --name pyproject --version 3.11

# Activate: source .devenv/projects/pyproject/activate.sh
```

#### Go

```bash
fedora-pop dev-env golang --name goapp --version 1.21

# Activate: source .devenv/projects/goapp/activate.sh
```

#### Rust

```bash
fedora-pop dev-env rust --name rustapp
```

#### Node.js

```bash
fedora-pop dev-env node --name nodeapp --version 20
```

### Docker Integration

```bash
# Create development network
fedora-pop dev-env docker --name devnet

# Setup database container
fedora-pop dev-env database --type postgres --name devdb

# Generate docker-compose.yml
fedora-pop dev-env compose
```

## System Recovery & Repair

Emergency tools for system recovery and repair.

```bash
fedora-pop recovery [command] [options]
```

### Recovery Commands

```bash
# Boot into recovery mode
fedora-pop recovery boot-recovery

# Repair GRUB bootloader
sudo fedora-pop recovery repair-boot

# Reset SELinux file labels
sudo fedora-pop recovery selinux-restore

# Restore default configurations
sudo fedora-pop recovery restore-configs

# Fix corrupted package database
sudo fedora-pop recovery fix-packages

# Check filesystem integrity
sudo fedora-pop recovery fsck

# Reset network configuration
sudo fedora-pop recovery network-reset

# Repair file permissions
sudo fedora-pop recovery permissions-fix

# Verify system integrity
fedora-pop recovery verify-system
```

### Backup & Restore

```bash
# Create system backup
sudo fedora-pop recovery backup --backup /mnt/backup

# Restore from backup
sudo fedora-pop recovery restore --restore /mnt/backup/system.tar.gz
```

## System Snapshots & Rollback

Create snapshots for easy system rollback.

```bash
fedora-pop snapshot [command] [options]
```

### Snapshot Operations

```bash
# Create snapshot
sudo fedora-pop snapshot create --tag pre-update --desc "Before kernel update"

# List snapshots
fedora-pop snapshot list

# Show snapshot details
fedora-pop snapshot info snapshot-20261206-143022

# Rollback to snapshot
sudo fedora-pop snapshot rollback --name snapshot-20261206-143022

# Restore specific file
sudo fedora-pop snapshot restore --name snapshot-20261206-143022 --file /etc/fstab

# Delete snapshot
sudo fedora-pop snapshot delete --name snapshot-old-20261101
```

### Snapshot Management

```bash
# Schedule automatic snapshots
sudo fedora-pop snapshot schedule --interval daily

# Mount snapshot for browsing
sudo fedora-pop snapshot mount --name snapshot-20261206

# Unmount snapshot
sudo fedora-pop snapshot umount --name snapshot-20261206

# Clean up old snapshots
sudo fedora-pop snapshot cleanup

# Check snapshot status
fedora-pop snapshot status
```

## Performance Tuning Profiles

Apply pre-configured tuning profiles for different workloads.

```bash
fedora-pop tuning [command]
```

### Available Profiles

1. **Gaming** - Ultra-low latency, maximum performance
   ```bash
   fedora-pop tuning apply --profile gaming
   ```

2. **Development** - Balanced performance, fast compilation
   ```bash
   fedora-pop tuning apply --profile development
   ```

3. **AI/ML** - GPU optimization, memory tuning
   ```bash
   fedora-pop tuning apply --profile ai-ml
   ```

4. **Server** - High throughput, efficiency
   ```bash
   fedora-pop tuning apply --profile server
   ```

5. **Power-Saving** - Battery life optimization
   ```bash
   fedora-pop tuning apply --profile power-saving
   ```

6. **Headless** - Minimal services, resource optimization
   ```bash
   fedora-pop tuning apply --profile headless
   ```

### Tuning Operations

```bash
# List available profiles
fedora-pop tuning list

# Show current profile
fedora-pop tuning current

# Verify profile is applied
fedora-pop tuning verify --profile gaming

# Benchmark profile impact
fedora-pop tuning benchmark --profile gaming

# Create custom profile
fedora-pop tuning create --profile custom

# Describe profile
fedora-pop tuning describe --profile development
```

## Automated Testing Framework

Comprehensive testing for system customizations and health.

```bash
fedora-pop test-system [command]
```

### Test Categories

```bash
# Quick validation
fedora-pop test-system quick

# Full test suite
fedora-pop test-system full

# Boot process tests
fedora-pop test-system boot

# Network tests
fedora-pop test-system network

# Storage tests
fedora-pop test-system storage

# Performance regression tests
fedora-pop test-system performance

# Security posture verification
fedora-pop test-system security

# Hardware compatibility checks
fedora-pop test-system hardware

# Application tests
fedora-pop test-system applications
```

## Utility Tools

### Fast Package Search

```bash
fp-search [OPTIONS] QUERY

# Search by name
fp-search gcc

# Search in descriptions
fp-search -d "compiler"

# Search in files
fp-search -f "/usr/bin/make"

# Use cache
fp-search -c python

# Refresh cache
fp-search --refresh
```

### Smart Package Installer

```bash
fp-install [OPTIONS] PACKAGES...

# Install package
fp-install gcc

# Install multiple packages
fp-install git python3 nodejs

# Auto-confirm
fp-install -y vim

# Search before install
fp-install -s "C compiler"

# No dependencies
fp-install --no-deps package
```

### Performance Benchmarking

```bash
fp-benchmark [BENCHMARK] [OPTIONS]

# CPU benchmark
fp-benchmark cpu

# Memory benchmark
fp-benchmark memory -d 60

# Disk I/O benchmark
fp-benchmark disk -s large

# Network benchmark
fp-benchmark network

# Boot time
fp-benchmark boot

# Quick check
fp-benchmark quick

# All benchmarks
fp-benchmark all --export results.txt
```

## Bash Aliases & Functions

The toolkit includes convenient shell aliases and functions. Source them:

```bash
source /etc/profile.d/fedora-pop-tools.sh
```

### Available Aliases

```bash
fp-status       # Quick system status
fp-bench        # Quick benchmark
fp-sec          # Security check
fp-hw           # Hardware info
fp-mon          # System monitor
fp-upd          # Update check
fp-dev          # Dev environment
fp-snap         # Snapshots
fp-recover      # Recovery tools
fp-test         # System tests
fp-tune         # Tuning profiles
```

### Available Functions

```bash
# System diagnosis
fp-diagnose

# Quick performance check
fp-quick-bench

# Create new project
fp-new-project myapp python

# Snapshot before changes
fp-snapshot-before upgrade

# List recent snapshots
fp-snapshots

# Profile command
fp-profile-cmd myapp arg1 arg2

# Full test suite
fp-full-test
```

## Configuration

### Environment Variables

```bash
# Snapshot directory
export SNAPSHOT_DIR=/var/snapshots

# Dev environment location
export DEV_HOME=.devenv

# Tuning profiles
export TUNING_DIR=/etc/tuned/profiles

# Test results
export TEST_RESULTS_DIR=.test-results
```

### Shell Customization

Add to your `~/.bashrc`:

```bash
# Source Fedora-Pop tools
source /etc/profile.d/fedora-pop-tools.sh

# Custom aliases
alias sys-diag='fp-diagnose'
alias sys-bench='fp-quick-bench'
alias before-update='fp-snapshot-before update'
```

## Common Workflows

### Pre-Update Workflow

```bash
# 1. Create snapshot
fedora-pop snapshot create --tag pre-update --desc "Before system update"

# 2. Run tests
fedora-pop test-system full

# 3. Check security
fedora-pop security-check

# 4. Perform update
sudo dnf upgrade -y

# 5. Verify system
fedora-pop test-system quick
```

### Development Setup Workflow

```bash
# 1. Create project environment
fedora-pop dev-env create --name myproject --type python --version 3.11

# 2. Activate environment
source .devenv/projects/myproject/activate.sh

# 3. Apply development tuning
fedora-pop tuning apply --profile development

# 4. Install dependencies
fp-install git gcc make python3-devel

# 5. Start development
cd .devenv/projects/myproject
```

### Performance Optimization Workflow

```bash
# 1. Check current performance
fp-benchmark quick
fedora-pop tuning current

# 2. Apply gaming profile
fedora-pop tuning apply --profile gaming

# 3. Verify changes
fedora-pop tuning verify

# 4. Benchmark improvement
fp-benchmark cpu

# 5. Check stability
fedora-pop test-system quick
```

### System Recovery Workflow

```bash
# 1. Boot into recovery
fedora-pop recovery boot-recovery
# (reboot)

# 2. Check system
fedora-pop recovery verify-system

# 3. Repair issues
fedora-pop recovery permissions-fix
fedora-pop recovery selinux-restore

# 4. Fix packages
fedora-pop recovery fix-packages

# 5. Restore from backup if needed
fedora-pop recovery restore --restore /backup/system.tar.gz
```

## Advanced Usage

### Custom Tuning Profiles

Create custom profiles in `/etc/tuned/profiles/`:

```bash
fedora-pop tuning create --profile custom-workload

# Edit /etc/tuned/profiles/custom-workload/tuned.conf
# Apply
fedora-pop tuning apply --profile custom-workload
```

### Automated Testing

Create test scripts that use the testing framework:

```bash
#!/bin/bash
fedora-pop test-system full --save-logs
# Results in .test-results/
```

### Performance Profiling

Profile applications with detailed CPU and memory analysis:

```bash
fedora-pop profile /path/to/app arg1 arg2
perf report  # View results
```

## Troubleshooting

### Tools Not Found

Ensure toolkit is installed:
```bash
which fedora-pop
# Should be /usr/bin/fedora-pop
```

### Permission Denied

Some commands require root:
```bash
sudo fedora-pop recovery fix-packages
```

### Cache Issues

Clear and rebuild caches:
```bash
fp-search --refresh
sudo dnf clean all
sudo dnf makecache
```

## Support & Documentation

For more information:
```bash
fedora-pop --help
fedora-pop [command] --help
man fedora-pop
```

## License

Fedora-Pop Developer Toolkit - Part of Fedora-Pop OSRemix
Distributed under GPL v3

---

**Last Updated**: December 2026
**Version**: 2.0.0
