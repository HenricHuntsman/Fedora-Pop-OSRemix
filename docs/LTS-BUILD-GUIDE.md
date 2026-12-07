# Building Fedora-Pop LTS Edition

This guide provides step-by-step instructions for building, testing, and releasing the Fedora-Pop LTS variant for enterprise customers.

---

## Table of Contents

1. [Quick Start](#quick-start)
2. [Build Environment](#build-environment)
3. [Building Locally](#building-locally)
4. [CI/CD Pipeline](#cicd-pipeline)
5. [Release Process](#release-process)
6. [Testing & Verification](#testing--verification)
7. [Customization](#customization)

---

## Quick Start

### Build LTS ISO (Local)

```bash
# Clone repository
git clone https://github.com/fedora-pop/remix.git
cd remix

# Build LTS variant (uses Podman container)
make build-lts

# Output: build/Fedora-Pop-45-LTS.iso
# Size: ~2.5-3.0 GB
# Time: 30-60 minutes (depending on network/disk)

# Verify checksum
make sha256
```

### Create Installation Media

```bash
# Download checksum
sha256sum build/Fedora-Pop-45-LTS.iso > LTS.sha256

# Verify integrity
sha256sum -c LTS.sha256

# Write to USB (Linux)
sudo dd if=build/Fedora-Pop-45-LTS.iso of=/dev/sdX bs=4M status=progress sync

# or use Balena Etcher (GUI)
# https://www.balena.io/etcher/
```

### Boot & Install

1. Insert USB, reboot, select USB in BIOS/UEFI boot menu
2. Wait for Fedora-Pop splash screen (10-15 seconds)
3. Live desktop appears (auto-login as `pop`)
4. Click "Install" button to launch Anaconda installer
5. Follow standard Fedora installation wizard
6. Create user account with password
7. Reboot into installed system

---

## Build Environment

### System Requirements

| Requirement | Minimum | Recommended |
|---|---|---|
| **OS** | Pop!_OS 22.04 LTS or Fedora 45+ | Fedora 45+ |
| **CPU** | 4 cores | 8+ cores |
| **RAM** | 8 GB | 16+ GB |
| **Storage** | 50 GB free | 100+ GB free (SSD) |
| **Network** | 10 Mbps | 100+ Mbps |

### Prerequisites

```bash
# Install Podman (container runtime)
# On Pop!_OS/Ubuntu:
sudo apt-get install -y podman

# On Fedora:
sudo dnf install -y podman

# Verify installation
podman --version
# Output: podman version 4.5+ or later

# Verify loop device access (required for livecd-creator)
ls -l /dev/loop*
# Should show /dev/loop0, /dev/loop1, etc.
```

### Clone Repository

```bash
# Clone the full repository
git clone https://github.com/fedora-pop/remix.git
cd remix

# Verify LTS kickstart exists
ls -lh kickstart/fedora-pop-lts.ks
# Should show ~18 KB file

# Verify build scripts
ls -lh scripts/build-*.sh
```

---

## Building Locally

### Standard Build (Non-LTS)

```bash
# Build GNOME variant (default, fastest)
make gnome
# Output: build/Fedora-Pop-45-GNOME.iso

# Build KDE variant
make kde
# Output: build/Fedora-Pop-45-KDE.iso

# Build Cinnamon variant
make cinnamon
# Output: build/Fedora-Pop-45-Cinnamon.iso

# Build all three (sequential, slow)
make all
# Outputs all three ISOs in build/
```

### LTS Build (Enterprise)

```bash
# Build LTS variant (single GNOME-based, enterprise-focused)
make build-lts
# Output: build/Fedora-Pop-45-LTS.iso
# Time: 30-60 minutes (longer than standard builds)
# Features: Stable packages, 3-year support guarantees

# Or use build script directly:
bash scripts/build-on-host.sh lts
```

### Build Output

After successful build:

```bash
# List generated ISOs
ls -lh build/Fedora-Pop-*.iso

# Check total size
du -sh build/

# Example output:
# -rw-r--r-- 1 user user 2.6G Nov 30 12:00 build/Fedora-Pop-45-LTS.iso
# -rw-r--r-- 1 user user 2.5G Nov 30 10:30 build/Fedora-Pop-45-GNOME.iso
```

### Customizing the LTS Build

#### Method 1: Modify Kickstart (Most Flexible)

```bash
# Edit kickstart file
nano kickstart/fedora-pop-lts.ks

# Key sections to customize:
# 1. Repositories (lines ~40-45)
# 2. Packages section (lines ~65-500)
# 3. Post-install scripts (lines ~500-700)

# Save changes and rebuild
make build-lts
```

#### Method 2: Extend Overlay

```bash
# Add custom files to live environment
mkdir -p overlay/etc/myconfig
echo "custom-setting=value" > overlay/etc/myconfig/settings.conf

# Rebuild
make build-lts

# Custom files will be in /etc/myconfig on installed system
```

#### Method 3: Create Custom Variant

```bash
# Create new kickstart based on LTS
cp kickstart/fedora-pop-lts.ks kickstart/fedora-pop-lts-custom.ks

# Edit custom variant
nano kickstart/fedora-pop-lts-custom.ks

# Update build script to support custom variant
# (Edit scripts/build-in-fedora.sh to add case statement)

# Build custom variant
bash scripts/build-in-fedora.sh lts-custom
```

---

## CI/CD Pipeline

### GitHub Actions Workflow

Fedora-Pop uses automated CI/CD to build all variants on every push:

**Location:** `.github/workflows/build-and-test.yml`

#### Workflow Stages

1. **Checkout** - Clone latest repository
2. **Install Dependencies** - Install podman, build tools
3. **Validate Kickstart** - Check syntax and structure
4. **Build ISOs** - Build all 4 variants (gnome, kde, cinnamon, lts)
5. **Run Tests** - Execute comprehensive test suite
6. **Generate Checksums** - Create SHA256 verification files
7. **Security Scan** - Check for hardcoded secrets, vulnerabilities
8. **Upload Artifacts** - Store ISOs for 30 days

#### Triggering CI/CD

```bash
# Push to main branch (triggers full build)
git commit -am "Update LTS packages"
git push origin main

# Check workflow status
# GitHub Actions → build-and-test workflow

# View build logs
# GitHub Actions → build-and-test → build job → LTS variant logs
```

#### LTS Variant in CI/CD

The matrix now includes LTS:

```yaml
strategy:
  matrix:
    variant: [gnome, kde, cinnamon, lts]
```

Each variant builds in parallel, taking ~30-60 minutes total.

#### Accessing Build Artifacts

```bash
# From GitHub Actions UI:
1. Go to Actions tab
2. Click latest workflow run
3. Scroll to "Artifacts" section
4. Download "Fedora-Pop-lts-ISO"
5. Download "SHA256SUMS-lts"

# From command line (requires gh CLI):
gh run download <run-id> -n "Fedora-Pop-lts-ISO"
gh run download <run-id> -n "SHA256SUMS-lts"
```

---

## Release Process

### Pre-Release Checklist

- [ ] Update LTS kickstart version/date comments
- [ ] Update docs/LTS-VARIANT.md with new features
- [ ] Update docs/LTS-RELEASE-NOTES.md with changelog
- [ ] Run full test suite: `make verify`
- [ ] Create GitHub release notes (draft)
- [ ] Test on clean VM/hardware (optional but recommended)

### Creating a Release

```bash
# 1. Create release branch
git checkout -b release/lts-45.1

# 2. Update version markers
# In kickstart/fedora-pop-lts.ks:
# - Update LTS_RELEASE_DATE
# - Update comments with version/date

# 3. Build final ISO
make build-lts

# 4. Generate checksums
make sha256
# Output: build/SHA256SUMS

# 5. Test ISO
make verify

# 6. Commit changes
git add -A
git commit -m "Release: Fedora-Pop LTS 45.1 (2024-11-30)

- Updated LTS variant with Fedora 45.1 security patches
- Enhanced enterprise documentation
- Verified zero telemetry and security hardening
- Support window: 2-3 years from release (until 2027-11-30)

Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>"

# 7. Create GitHub release
gh release create v45.1-lts \
  --title "Fedora-Pop LTS 45.1 (2024-11-30)" \
  --notes "Long-Term Support variant for enterprise customers" \
  build/Fedora-Pop-45-LTS.iso \
  build/SHA256SUMS

# 8. Update stable branch
git checkout main
git merge release/lts-45.1
git push origin main

# 9. Announce release
# - Email announcement to users
# - Post on forums
# - Update website downloads page
```

### Release Naming Convention

**ISO Filename Format:**
```
Fedora-Pop-45-LTS.iso                    # Official release
Fedora-Pop-45.1-LTS.iso                  # Point update
Fedora-Pop-45-LTS-2024-11-30.iso         # Date-tagged
```

**GitHub Release Tags:**
```
v45.1-lts                  # Main LTS release
v45.1-lts-patch1           # Security patch
v45.1-lts+kernel-update    # Kernel update release
```

---

## Testing & Verification

### Pre-Build Validation

```bash
# Check kickstart syntax
bash scripts/validate-kickstart.sh kickstart/fedora-pop-lts.ks

# Run shellcheck on build scripts
shellcheck scripts/build-*.sh

# Verify package list (no duplicates)
grep "^[a-z]" kickstart/fedora-pop-lts.ks | sort -u | wc -l
```

### Post-Build Testing

```bash
# Generate and verify checksums
cd build
sha256sum -c SHA256SUMS
# Output: "Fedora-Pop-45-LTS.iso: OK"

# Check ISO metadata
file Fedora-Pop-45-LTS.iso
# Output: "ISO 9660 CD-ROM filesystem data"

# Verify boot sectors
isoinfo -R -f Fedora-Pop-45-LTS.iso | head -20
```

### Full Test Suite

```bash
# Run comprehensive verification
make verify

# Tests included:
# 1. ISO boot with BIOS/UEFI
# 2. Install to virtual disk
# 3. First boot and login
# 4. Package verification
# 5. Security hardening checks
# 6. Performance benchmarks
# 7. Zero telemetry verification

# Results: build/test-results.log
cat build/test-results.log
```

### Installation Testing

```bash
# Method 1: QEMU (Linux)
make qemu_bios
# Boots with BIOS firmware, test installation

# Method 2: QEMU with UEFI
make qemu_uefi
# Boots with UEFI firmware, test Secure Boot

# Method 3: VirtualBox (Recommended for stability)
# 1. File → New → Create VM
# 2. Set 4+ GB RAM, 50+ GB storage
# 3. Mount ISO, start VM
# 4. Follow installation wizard
# 5. Boot installed system
# 6. Run: sudo dnf check-update (should find updates only)

# Method 4: Real Hardware (Best Test)
# 1. Write ISO to USB
# 2. Boot on target system
# 3. Test all hardware (WiFi, Bluetooth, USB, graphics)
# 4. Install to target disk
# 5. Verify all functionality post-install
```

### Security Verification

```bash
# Check LTS-specific security features
grep -n "selinux\|firewall\|audit" build/test-results.log

# Verify packages don't include telemetry
grep -v "^#" kickstart/fedora-pop-lts.ks | grep -i "abrt\|crash\|telemetry\|whoopsie" && echo "⚠️  Telemetry package found!" || echo "✅ No telemetry packages"

# Check for hardcoded secrets/passwords
grep -n "password\|secret\|key" kickstart/fedora-pop-lts.ks | grep -v "^#" | grep -v "authselect\|rootpw"
```

---

## Customization Guide

### Adding Packages

```bash
# Edit kickstart packages section
nano kickstart/fedora-pop-lts.ks

# Add package (maintain alphabetical order where possible):
# Example: Add PostgreSQL for database server
echo "
# ---- Databases (Optional for server installations) ----
postgresql-server
postgresql-contrib
postgresql-libs
" >> kickstart/fedora-pop-lts.ks

# Rebuild
make build-lts

# Verify package is included
isoinfo -R -f build/Fedora-Pop-45-LTS.iso | grep -i postgresql
```

### Removing Packages

```bash
# Edit kickstart, comment out or delete packages
nano kickstart/fedora-pop-lts.ks

# Example: Remove gaming packages for server variant
# (Comment out Wine, GameMode, etc.)
# Games: Wine, Mesa Vulkan, GameMode
# # wine
# # wine-core
# # gamemode

# Rebuild
make build-lts

# Verify package removal
# (Build will fail if package doesn't exist - that's OK)
```

### Modifying Post-Install Scripts

```bash
# Edit post-install section
nano kickstart/fedora-pop-lts.ks

# Scroll to %post section (around line 500)
# Modify configuration as needed
# Examples:
# - Change kernel parameters in sysctl.d
# - Modify systemd services
# - Add custom motd or issue banner
# - Configure network settings
# - Install enterprise-specific software

# Rebuild and test
make build-lts
make verify
```

### Creating Organization-Specific Variants

```bash
# Example: Enterprise Finance Variant with specific tools

cp kickstart/fedora-pop-lts.ks kickstart/fedora-pop-lts-finance.ks

# Edit for finance requirements:
# 1. Add packages: openssl, gnupg, aide, vault, hashicorp-consul
# 2. Add security: fips, selinux-policy-devel
# 3. Modify post: custom firewall rules, compliance logging
# 4. Add documentation: compliance checklist

# Update build script to support new variant
# (Add case statement in scripts/build-in-fedora.sh)

bash scripts/build-in-fedora.sh lts-finance
# Output: build/Fedora-Pop-45-LTS-Finance.iso
```

---

## Troubleshooting

### Build Fails: "Cannot allocate loop device"

**Problem:** `livecd-creator` needs loop device access  
**Solution:** Run with sudo or use rootful Podman

```bash
# Option 1: Use sudo
sudo make build-lts

# Option 2: Configure rootful Podman
sudo systemctl start podman
sudo chmod 666 /dev/loop-control
make build-lts
```

### Build Fails: "Kickstart package not found"

**Problem:** Package doesn't exist in Fedora 45 repos  
**Solution:** Remove or use `--optional` flag

```bash
# Option 1: Remove unknown package
grep "package-name" kickstart/fedora-pop-lts.ks
# Remove line and rebuild

# Option 2: Check if name changed
dnf search "package-name"  # Find correct name

# Option 3: Mark as optional (if critical)
# Already done: %packages --ignoremissing
# (Will skip missing packages gracefully)
```

### Build Succeeds but ISO Won't Boot

**Problem:** UEFI boot failure or BIOS/UEFI mismatch  
**Solution:** Test with both boot modes

```bash
# BIOS boot (legacy)
make qemu_bios

# UEFI boot (modern, recommended)
make qemu_uefi

# If UEFI fails, verify boot sectors in kickstart:
grep -n "shim\|grub2\|efibootmgr" kickstart/fedora-pop-lts.ks
# Should include: shim-x64, grub2-efi-x64, grub2-efi-x64-cdboot
```

### Installation Hangs or Fails

**Problem:** Installer freezes or crashes  
**Solution:** Check hardware resources and ISO integrity

```bash
# Verify ISO integrity
sha256sum -c build/SHA256SUMS
# Must show "OK"

# Test with more resources
# VM settings: 6+ GB RAM, 4+ cores
# Disk: 50+ GB, SSD preferred

# Check for installer issues
# Install from live USB with verbose logging:
# Boot option: "debug" or "dracut.debug"
```

### Performance Issues Post-Install

**Problem:** Slow boot, high memory usage  
**Solution:** Verify system configuration

```bash
# Check boot time
systemd-analyze

# Identify slow services
systemd-analyze blame

# Check memory usage
free -h

# Disable unnecessary services
systemctl list-unit-files | grep enabled
systemctl disable service-name  # Disable unnecessary services
```

---

## Resources

| Resource | Link |
|----------|------|
| **LTS Documentation** | [docs/LTS-VARIANT.md](../docs/LTS-VARIANT.md) |
| **LTS Release Notes** | [docs/LTS-RELEASE-NOTES.md](../docs/LTS-RELEASE-NOTES.md) |
| **Main Build Guide** | [QUICK_START_BUILD.md](../docs/QUICK_START_BUILD.md) |
| **CI/CD Workflow** | [.github/workflows/build-and-test.yml](../../.github/workflows/build-and-test.yml) |
| **GitHub Repository** | https://github.com/fedora-pop/remix |
| **Fedora Kickstart Docs** | https://pykickstart.readthedocs.io |
| **livecd-creator Guide** | https://fedoraproject.org/wiki/Tools/livecd-creator |

---

## Support

**Issues or Questions?**
- GitHub Issues: https://github.com/fedora-pop/remix/issues
- Discussions: https://github.com/fedora-pop/remix/discussions
- Email: support@fedora-pop.org

---

**Last Updated:** 2024-11-30  
**Maintained By:** Fedora-Pop Development Team
