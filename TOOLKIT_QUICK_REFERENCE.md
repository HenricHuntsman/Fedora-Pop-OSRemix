# Fedora-Pop Developer Toolkit - Quick Reference Card

## Main Command Structure
```
fedora-pop [COMMAND] [SUBCOMMAND] [OPTIONS]
```

## Core Commands Reference

### System Information & Monitoring
```bash
fedora-pop status              # Full system status
fedora-pop hardware-info       # Hardware details
fedora-pop monitor             # System monitor (htop/top)
fedora-pop update-check        # Check for updates
```

### Performance & Benchmarking
```bash
fedora-pop benchmark           # Standard benchmarks
fp-benchmark quick             # Quick performance check
fp-benchmark cpu               # CPU benchmark
fp-benchmark memory -d 60      # Memory test (60s)
fp-benchmark disk              # Disk I/O test
fp-benchmark all               # All benchmarks
```

### Security & System Health
```bash
fedora-pop security-check      # Full security audit
fedora-pop test-system quick   # Quick validation
fedora-pop test-system full    # Complete test suite
fedora-pop recovery verify-system  # Verify integrity
```

### Optimization & Tuning
```bash
fedora-pop optimize --profile development   # Apply optimization
fedora-pop tuning list                      # List profiles
fedora-pop tuning apply --profile gaming    # Apply profile
fedora-pop tuning current                   # Show current
fedora-pop tuning verify                    # Verify settings
```

### Development Environments
```bash
fedora-pop dev-env init              # Initialize
fedora-pop dev-env create --name app --type python  # Create
fedora-pop dev-env list              # List projects
fedora-pop dev-env shell             # Enter shell
fedora-pop dev-env docker --name net # Docker network
fedora-pop dev-env database --type postgres  # Database
```

### System Snapshots
```bash
fedora-pop snapshot create --tag pre-update  # Create
fedora-pop snapshot list                     # List
fedora-pop snapshot info name                # Info
fedora-pop snapshot rollback --name name     # Rollback
fedora-pop snapshot status                   # Status
```

### System Recovery
```bash
fedora-pop recovery verify-system        # Check system
fedora-pop recovery repair-boot          # Fix GRUB
fedora-pop recovery fix-packages         # Fix DNF
fedora-pop recovery selinux-restore      # SELinux
fedora-pop recovery permissions-fix      # Permissions
fedora-pop recovery backup               # Backup system
fedora-pop recovery restore              # Restore
```

### Package Management
```bash
fp-search gcc                      # Search package
fp-search -d "compiler"            # Search description
fp-install gcc                     # Install package
fp-install -y vim                  # Install (auto-confirm)
fp-install -s python               # Search & install
```

## Utility Commands

```bash
fp-search [OPTIONS] QUERY          # Package search
fp-install [OPTIONS] PACKAGES      # Smart installer
fp-benchmark [BENCHMARK] [OPTIONS] # Benchmarking
```

## Available Tuning Profiles

| Profile | Use Case | CPU | Memory | Power |
|---------|----------|-----|--------|-------|
| gaming | Gaming | Max | High | High |
| development | Coding | Balanced | High | Medium |
| ai-ml | AI/ML | High | Very High | High |
| server | Servers | Balanced | High | Medium |
| power-saving | Laptop | Min | Medium | Low |
| headless | Server (no UI) | Balanced | Medium | Low |

## Quick Workflows

### Pre-Update
```bash
fedora-pop snapshot create --tag pre-update
fedora-pop test-system full
sudo dnf upgrade -y
fedora-pop test-system quick
```

### New Python Project
```bash
fedora-pop dev-env create --name myapp --type python
source .devenv/projects/myapp/activate.sh
fp-install gcc python3-devel
```

### Performance Gaming
```bash
fedora-pop tuning apply --profile gaming
# ... play game ...
fedora-pop tuning apply --profile balanced
```

### System Recovery
```bash
fedora-pop recovery verify-system
fedora-pop recovery permissions-fix
fedora-pop recovery selinux-restore
fedora-pop recovery fix-packages
```

## Shell Aliases (after sourcing /etc/profile.d/fedora-pop-tools.sh)

```bash
fp-status       # System status
fp-bench        # Quick benchmark
fp-sec          # Security check
fp-hw           # Hardware info
fp-mon          # System monitor
fp-upd          # Update check
fp-dev          # Dev environments
fp-snap         # Snapshots
fp-recover      # Recovery
fp-test         # System tests
fp-tune         # Tuning
```

## Helper Functions

```bash
fp-diagnose                      # Full system diagnosis
fp-quick-bench                   # Quick performance check
fp-new-project myapp python      # Create project
fp-snapshot-before               # Create snapshot
fp-snapshots                     # List recent
fp-profile-cmd app arg           # Profile command
fp-full-test                     # Complete test suite
```

## Common Options

```bash
-h, --help           Show help
-v, --verbose        Verbose output
--dry-run            Show what would happen
-y, --yes            Skip confirmation
-d, --duration N     Duration in seconds
-s, --size SIZE      Dataset size
--refresh            Refresh cache
```

## Directory Shortcuts

```bash
# Dev environment
export DEV_HOME=.devenv

# Snapshots
export SNAPSHOT_DIR=/var/snapshots

# Tuning profiles
export TUNING_DIR=/etc/tuned/profiles

# Test results
export TEST_RESULTS_DIR=.test-results
```

## Critical Commands (Require sudo)

```bash
sudo fedora-pop recovery fix-packages
sudo fedora-pop recovery repair-boot
sudo fedora-pop recovery selinux-restore
sudo fedora-pop recovery permissions-fix
sudo fedora-pop snapshot create
sudo fedora-pop snapshot rollback
```

## Troubleshooting Quick Fixes

```bash
# System feels slow
fedora-pop tuning apply --profile development
fedora-pop test-system quick

# Package manager broken
sudo fedora-pop recovery fix-packages
sudo dnf check

# Boot problems
sudo fedora-pop recovery repair-boot

# File permission issues
sudo fedora-pop recovery permissions-fix

# Need to rollback
fedora-pop snapshot list
fedora-pop snapshot rollback --name snapshot-name

# Check everything
fedora-pop recovery verify-system
fedora-pop test-system full
```

## Performance Tips

1. **Gaming**: Apply gaming profile before playing
   ```bash
   fedora-pop tuning apply --profile gaming
   ```

2. **Development**: Use development profile for fast compilation
   ```bash
   fedora-pop tuning apply --profile development
   ```

3. **Laptops**: Enable power-saving to extend battery
   ```bash
   fedora-pop tuning apply --profile power-saving
   ```

4. **Benchmarking**: Close applications first
   ```bash
   fedora-pop benchmark
   ```

5. **Recovery**: Create snapshots before major changes
   ```bash
   fedora-pop snapshot create --tag pre-update
   ```

## Documentation

- Full guide: `DEVELOPER_TOOLKIT_GUIDE.md`
- README: `TOOLKIT_README.md`
- Help: `fedora-pop --help`
- Command help: `fedora-pop [command] --help`

---

**Fedora-Pop Developer Toolkit v2.0.0**  
Production Ready ✅
