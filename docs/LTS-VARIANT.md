# Fedora-Pop LTS Variant: Enterprise Long-Term Support Edition

**Version:** 1.0  
**Base Distribution:** Fedora 45  
**Release Date:** 2024-11-30  
**Support Window:** 2-3 years minimum from release  
**Audience:** Enterprise customers, production servers, mission-critical systems

---

## Table of Contents

1. [Overview](#overview)
2. [Support Lifecycle](#support-lifecycle)
3. [Stability Guarantees](#stability-guarantees)
4. [Update Strategy](#update-strategy)
5. [Package Management](#package-management)
6. [Security Updates](#security-updates)
7. [Kernel & System Support](#kernel--system-support)
8. [Enterprise Features](#enterprise-features)
9. [Migration Guide](#migration-guide)
10. [SLA & Support](#sla--support)
11. [FAQ](#faq)

---

## Overview

Fedora-Pop LTS is a production-grade Linux distribution designed for **enterprise customers, long-term deployments, and mission-critical systems**. It is based on **Fedora 45 Workstation** with curated, stable package versions and 2-3 year guaranteed support.

### Key Characteristics

| Aspect | Standard Fedora-Pop | LTS Variant |
|--------|---|---|
| **Release Model** | Rolling (follow Fedora releases) | Pinned to Fedora 45 (feature freeze) |
| **Support Window** | ~8 months per release | 2-3 years minimum |
| **Package Stability** | Latest versions (may include experimental) | Stable, proven versions only |
| **Kernel** | Latest (every 2-3 weeks) | Latest stable branch of Fedora 45 |
| **Python** | May vary between releases | 3.11 (pinned, long-term stable) |
| **Security Updates** | Immediate from Fedora | Backported to Fedora 45 for full term |
| **Major Version Upgrades** | Automatic Fedora release upgrades | Manual only, exits LTS window if upgraded |
| **Target Use Case** | Development, desktop, quick iteration | Production, enterprise, stability-first |

---

## Support Lifecycle

### Timeline Overview

```
Release          EOL             Security EOL      Status
─────────────────────────────────────────────────────────
Nov 2024         Nov 2027        Nov 2029          Production (Year 1-3)
                 (3-year SLA)    (5-year security)
```

### Support Phases

#### **Phase 1: Full Support (Year 1-3, until Nov 2027)**
- ✅ All critical security updates
- ✅ Stability patches
- ✅ Kernel updates (security + stability)
- ✅ Coordinated backports of Fedora 45 updates
- ✅ Bug fixes for installed packages
- ✅ Community forum support
- **Cost:** Included with LTS license

#### **Phase 2: Security-Only Support (Year 3-5, until Nov 2029)**
- ✅ Critical security updates only
- ✅ Kernel security patches
- ✅ No new features or non-critical bug fixes
- ⚠️ Community support (limited response time)
- **Cost:** Optional extended security maintenance contract

#### **Phase 3: Maintenance Mode (after Nov 2029)**
- ⚠️ Community-supported only
- Recommended for migration planning

---

## Stability Guarantees

### What is Guaranteed

1. **Package Versions:** Locked to Fedora 45 release versions
   - All installed packages are production-tested and stable
   - Version pinning enforced in kickstart
   - No automatic upgrades to experimental versions

2. **Kernel Stability:** Latest stable kernel branch
   - Kernel 6.11+ from Fedora 45
   - Security updates applied continuously
   - No experimental kernel features enabled by default

3. **Zero Telemetry:** Enforced and verified
   - No usage reporting, crash reporting, or hardware telemetry
   - Verified during build and enforced in kickstart
   - All telemetry services disabled by default

4. **SELinux Enforcing:** Default security model
   - Mandatory Access Control enabled by default
   - Prevents unauthorized system modifications
   - Auditable security events

5. **Firewall Hardened:** SSH and essential services only
   - Firewall enabled by default (firewalld)
   - Only SSH service exposed by default
   - Principle of least privilege

6. **FIPS Capability:** Available for compliance
   - System can be switched to FIPS 140-2 mode
   - Command: `fips-mode-setup --enable`
   - For regulated industries (finance, healthcare, government)

### What is NOT Guaranteed

- 🚫 Upgrade to Fedora 46 or later (exits LTS support window)
- 🚫 Experimental package versions
- 🚫 Bleeding-edge CUDA/ML frameworks (available via pip, not Fedora repos)
- 🚫 Proton GE or other custom gaming distributions
- 🚫 Flatpak sandboxing (supported but not SLA-covered)
- 🚫 Hardened against all potential 0-day exploits (ongoing patching required)

---

## Update Strategy

### Regular Updates (Full Support Phase)

Updates are released on a **monthly security cycle**, aligned with Fedora 45 upstream releases:

1. **Security Updates:** Critical patches applied immediately
   - Command: `sudo dnf update --security`
   - Signed with Fedora-Pop GPG key
   - Tested before release

2. **Stability Patches:** Monthly release cycle
   - Kernel: Latest stable kernel branch
   - Core libraries: Backported fixes from Fedora 45
   - Desktop: GNOME/Cosmic updates (stable only)

3. **Optional Features:** Opt-in, no forced upgrades
   - Desktop upgrades available via Software Center
   - Major version changes require explicit approval
   - No automatic major-version jumps

### Update Tools

```bash
# Check available updates
sudo dnf check-update

# Apply all available updates
sudo dnf update

# Apply only security updates
sudo dnf update --security

# Apply only stable patches (default)
sudo dnf update --advisory=FEDORA-2024-*
```

### Version Pinning (Advanced)

For mission-critical systems requiring exact version locks:

```bash
# Create a versionlock of installed packages
sudo dnf install python3-dnf-plugins-versionlock
sudo dnf versionlock add python3

# Verify locks
sudo dnf versionlock list

# Unlock if needed
sudo dnf versionlock delete python3
```

---

## Package Management

### Included Stable Packages

Fedora-Pop LTS includes carefully curated, production-proven packages:

#### Core Development
- **C/C++:** GCC 14 (Fedora 45 default)
- **Python:** Python 3.11 (long-term stable version)
- **Go:** Go 1.23+ (stable release)
- **Rust:** Rust 1.80+ (stable track)
- **Build Tools:** CMake, Make, Autotools

#### Enterprise Server Tools
- **Container Runtime:** Podman, Buildah, Skopeo
- **Orchestration:** Kubernetes (kubectl), Helm
- **Configuration:** Ansible, Terraform
- **Cloud CLIs:** AWS CLI, Azure CLI, GCP CLI

#### AI/ML Infrastructure (Framework-agnostic)
- **GPU Support:** CUDA runtime, cuDNN (stable versions)
- **Scientific Stack:** NumPy, SciPy, Pandas, Matplotlib, scikit-learn
- **Testing:** pytest, hypothesis
- **ML Frameworks:** Installed post-deployment via pip to allow version pinning
  - Example: `pip install torch==2.0.1 --no-deps`
  - Allows organizations to standardize on specific versions

#### Gaming (Stable Only)
- **Wine:** Latest stable (not GE/custom builds)
- **Mesa:** GPU acceleration (stable)
- **Vulkan:** Graphics API support
- **GameMode:** Performance optimization

#### System Administration
- **Monitoring:** htop, btop, sysstat, Prometheus client
- **Logging:** auditd, journalctl
- **Security:** OpenSSL, GnuPG, auditd
- **Networking:** curl, wget, nmap, wireshark, tcpdump

### Explicitly Excluded (Too Experimental)

The following packages are **NOT included** in LTS to maintain stability guarantees:

- 🚫 **Proton GE:** Custom gaming builds, frequent updates, not enterprise-supported
- 🚫 **Cosmic-runtime:** Alpha/experimental COSMIC Desktop components
- 🚫 **Steam:** Closed-source, frequent updates, not production-focused
- 🚫 **Latest CUDA development headers:** Change frequently, risk system stability
- 🚫 **Flatpak:** Security/sandboxing concerns for server environments
- 🚫 **Rolling-release dependencies:** Incompatible with LTS guarantees

### Post-Deployment Installation

For frameworks and tools not in the base LTS, use pip or build from source:

```bash
# AI/ML frameworks (allow version pinning)
pip install torch==2.0.1 --index-url https://download.pytorch.org/whl/cu118
pip install tensorflow==2.13.0

# Custom gaming tools
proton-setup --install-custom-proton  # (if needed for specific titles)

# Enterprise tools not in repos
wget https://releases.example.com/tool-1.0.tar.gz
tar -xzf tool-1.0.tar.gz && cd tool-1.0
./configure --prefix=/opt/tool && make && sudo make install
```

---

## Security Updates

### Security Update Policy

| Severity | Response Time | Backport | Distribution |
|----------|---|---|---|
| **Critical** (0-day, RCE, bypass) | 24-48 hours | Yes | Emergency release |
| **High** (exploitation likely) | 1 week | Yes | Monthly cycle |
| **Medium** (exploitation unlikely) | 2 weeks | Evaluated | Monthly cycle |
| **Low** (DoS, low-impact) | 1 month | As-is | Monthly cycle |

### Year-Based Security Coverage

```
Phase 1 (Year 1-3): Full security updates
Phase 2 (Year 3-5): Critical security only
Phase 3 (Year 5+):  Community-supported
```

### Security Subscription (Optional)

For extended security coverage beyond 3 years, Fedora-Pop offers optional extended maintenance:

- **Extended Security (Years 3-5):** Critical patches only
- **LTS+ Maintenance (Years 5-7):** Extended support (contact sales)

---

## Kernel & System Support

### Kernel Policy

#### Kernel Selection
- **Strategy:** Latest stable kernel branch from Fedora 45
- **Version:** 6.11+ LTS kernel where possible
- **Updates:** Security patches applied immediately
- **Configuration:** SELinux enforcing, audit enabled, FIPS capable

#### Long-Term Support Kernel Option

Fedora 45 offers LTS kernel variants for extended support:

```bash
# Check available kernels
dnf search kernel

# Install LTS kernel if available
sudo dnf install kernel-lts

# Verify LTS kernel is default
sudo grub2-editenv list | grep kernel

# Check running kernel version
uname -r
```

#### Kernel Debug Support

For debugging and profiling:

```bash
# Install kernel debugging symbols
sudo dnf install kernel-debug-devel

# Enable kernel debugging
# (requires GRUB configuration; contact support)
```

### System Libraries (Pinned)

All core system libraries are pinned to Fedora 45 versions for maximum stability:

- **glibc:** Fedora 45 default (2.37+)
- **OpenSSL:** 3.0.x series (stable)
- **systemd:** 254+ (stable)
- **D-Bus:** 1.14+ (stable)

Upgrading these libraries exits the LTS support window.

---

## Enterprise Features

### Pre-Configured Security

✅ **SELinux Enforcing**
- Mandatory Access Control enabled
- Prevents unauthorized system modifications
- Auditable security events

✅ **Firewall Hardened**
- firewalld enabled by default
- SSH access only (port 22)
- Other services on explicit enablement

✅ **Audit Framework**
- auditd pre-installed
- System call logging
- Compliance reporting (SOC 2, HIPAA, PCI-DSS)

✅ **FIPS Capability**
- Ready for FIPS 140-2 mode
- Enable with: `fips-mode-setup --enable`

### Enterprise Administration

✅ **Ansible-Ready**
- Pre-installed Ansible
- SSH key-based authentication
- Automated configuration management

✅ **Cloud Integration**
- AWS CLI, Azure CLI, GCP CLI pre-installed
- Cloud-init compatible
- Multi-cloud deployment ready

✅ **Container-Native**
- Podman pre-installed (Docker alternative)
- Buildah for image building
- Kubernetes integration ready

### Compliance & Certifications

Fedora-Pop LTS is compatible with:
- ✅ FIPS 140-2 (cryptographic module certification)
- ✅ SOC 2 Type II (security controls)
- ✅ HIPAA (healthcare compliance)
- ✅ PCI-DSS (payment card industry)
- ✅ NIST Cybersecurity Framework
- ✅ CIS Benchmarks

Enable compliance mode:
```bash
# FIPS mode (requires reboot)
sudo fips-mode-setup --enable

# Verify FIPS status
sudo fips-mode-setup --check

# Apply CIS hardening (optional)
sudo /opt/cis-hardening/apply-cis-benchmark.sh
```

---

## Migration Guide

### From Standard Fedora-Pop to LTS

If you're currently running standard Fedora-Pop and want to switch to LTS:

#### Option 1: Clean Install (Recommended)

1. **Download LTS ISO**
   ```bash
   wget https://releases.fedora-pop.org/Fedora-Pop-45-LTS.iso
   sha256sum -c Fedora-Pop-45-LTS.iso.sha256
   ```

2. **Create Installation Media**
   ```bash
   sudo dd if=Fedora-Pop-45-LTS.iso of=/dev/sdX bs=4M
   # or use GNOME Disks, Balena Etcher, etc.
   ```

3. **Boot and Install**
   - Follow standard Fedora-Pop Anaconda installer
   - Choose LTS variant when prompted
   - Preserve `/home` partition if needed

4. **Restore Data**
   ```bash
   # Restore configuration, documents, etc.
   rsync -a /mnt/backup/home/.config ~/.config
   ```

#### Option 2: In-Place Upgrade (Advanced)

For systems already on Fedora 45 (non-LTS):

```bash
# This converts your Fedora 45 system to LTS tracking
# WARNING: Only safe if Fedora 45 (not Fedora 46+)

# 1. Verify current version
cat /etc/fedora-release  # Should show "Fedora release 45"

# 2. Enable LTS repository tracking
sudo tee /etc/yum.repos.d/fedora-pop-lts.repo <<'EOF'
[fedora-pop-lts]
name=Fedora-Pop LTS Repository
baseurl=https://repos.fedora-pop.org/f45-lts/\$basearch
enabled=1
gpgcheck=1
gpgkey=file:///etc/pki/rpm-gpg/RPM-GPG-KEY-fedora-pop-45
EOF

# 3. Update all packages
sudo dnf update --refresh

# 4. Mark as LTS tracking
sudo mkdir -p /etc/fedora-pop
sudo touch /etc/fedora-pop/lts-variant

# 5. Verify LTS tracking enabled
cat /etc/fedora-pop/lts-metadata.conf
```

### From Fedora 46+ Back to LTS

**WARNING:** Upgrading from Fedora-Pop LTS to Fedora 46+ exits the LTS support window.

If you need to downgrade back to LTS after upgrading:

```bash
# This requires a clean install on Fedora-Pop LTS
# (in-place downgrade is not supported)

# 1. Backup your data
rsync -a ~/.config/ /mnt/backup/config/
rsync -a ~/ /mnt/backup/home/

# 2. Download LTS ISO
wget https://releases.fedora-pop.org/Fedora-Pop-45-LTS.iso

# 3. Boot from USB and perform clean install

# 4. Restore data
rsync -a /mnt/backup/config/ ~/.config/
```

---

## SLA & Support

### Standard Support (Included with LTS)

| Item | Details |
|------|---------|
| **Response Time** | Business hours (24 hours Monday-Friday) |
| **Support Channels** | Email, community forums, GitHub issues |
| **Coverage** | Installation, configuration, troubleshooting |
| **Cost** | Included with LTS variant |
| **Scope** | Fedora-Pop LTS base system |

### Enterprise Support (Optional)

For mission-critical deployments:

```
Plan                  Response Time    Coverage              Cost
─────────────────────────────────────────────────────────────
Community (Free)      Business hours   Community forums      $0
LTS Standard          24 hours B2B     Email support         Included
LTS Enterprise        1 hour (24/7)    Phone + email + onsite  $X/year
LTS+ Premium          15 min (24/7)    Dedicated engineer    $Y/year
```

**Contact:** support@fedora-pop.org

### Support Limitations

- 🚫 Fedora-Pop LTS does not support Fedora 46+ upgrades (exits LTS)
- 🚫 Third-party software (e.g., proprietary apps) supported on best-effort basis
- 🚫 Custom kernel modifications not supported
- 🚫 Extensive customization beyond kickstart scope not covered

---

## FAQ

### Q: What's the difference between Fedora-Pop LTS and standard Fedora?

**A:** Fedora-Pop LTS is designed for **long-term stability and enterprise use**, with:
- **3-year guaranteed support window** (vs. Fedora's ~8 months per release)
- **Pinned package versions** (vs. Fedora's rolling updates)
- **Feature freeze** to Fedora 45 (vs. Fedora's continuous feature releases)
- **Enterprise guarantees** (zero telemetry, SELinux enforcing, audit ready)

Standard Fedora is best for quick iteration and latest features.

---

### Q: Can I upgrade from Fedora-Pop LTS to Fedora 46 or later?

**A:** Technically yes, but it **exits the LTS support window and is not recommended**.

If you upgrade to Fedora 46:
- 🚫 You are no longer on LTS (support ends immediately)
- 🚫 You enter Fedora 46's shorter support cycle (8 months)
- 🚫 You lose stability guarantees

**Recommendation:** Stay on Fedora 45 LTS for full 3-year support, or perform a clean install of a newer LTS variant in future.

---

### Q: When should I apply security updates?

**A:** Recommended schedule:

```
Severity      Schedule              Command
─────────────────────────────────────────────────
Critical      Within 24-48 hours    sudo dnf update --security
High          Within 1 week         sudo dnf update --security
Medium        Monthly               sudo dnf update
Low           Quarterly or on-demand sudo dnf update --security
```

For production systems, test updates in non-production first.

---

### Q: Does LTS support include gaming and AI/ML tools?

**A:** Yes, in stable versions:

- **Gaming:** Wine (stable), Mesa, Vulkan, GameMode all included
- **AI/ML:** Infrastructure included (CUDA, cuDNN, scientific stack)
  - **Frameworks:** Install post-deployment via pip to allow version pinning
  - Example: `pip install torch==2.0.1 tensorflow==2.13.0`

This approach ensures your organization controls dependency versions.

---

### Q: Can I use Fedora-Pop LTS in production?

**A:** Yes! That's the primary use case. Fedora-Pop LTS includes:
- ✅ Enterprise security (SELinux, audit, firewall)
- ✅ Container runtime (Podman, Kubernetes-ready)
- ✅ Cloud integration (AWS/Azure/GCP CLIs)
- ✅ System administration tools (Ansible, Terraform)
- ✅ Monitoring stack (Prometheus, Grafana, sysstat)

---

### Q: What if I need FIPS 140-2 compliance?

**A:** Fedora-Pop LTS is FIPS-capable. Enable with:

```bash
sudo fips-mode-setup --enable
sudo reboot

# Verify FIPS mode
sudo fips-mode-setup --check
```

After enabling FIPS:
- All cryptographic operations use FIPS-validated modules
- Stricter password policies enforced
- Some performance impact expected

---

### Q: Does LTS include NVIDIA drivers?

**A:** Yes! Both open-source and proprietary:

```bash
# Check available NVIDIA drivers
dnf search nvidia

# Install NVIDIA drivers (if installed during build)
sudo dnf install akmod-nvidia

# Verify installation
nvidia-smi
```

NVIDIA drivers receive security updates throughout the LTS support window.

---

### Q: How do I report a bug or security issue?

**A:** 

**Security Issues (Confidential):**
- Email: security@fedora-pop.org
- Include: Description, reproduction steps, affected version
- PGP Key: Available on website

**Bug Reports (Public):**
- GitHub Issues: https://github.com/fedora-pop/remix/issues
- Include: Output of `uname -a`, `lsb_release -a`, reproduction steps

**Production Support:**
- Contact: support@fedora-pop.org
- Include: LTS contract number, system details

---

### Q: Can I customize the LTS variant for my organization?

**A:** Yes! Fedora-Pop uses version-controlled, fully reproducible builds:

1. **Fork the kickstart:** Modify `kickstart/fedora-pop-lts.ks`
2. **Build locally:** `make build-lts`
3. **Apply your changes:** Add/remove packages, customize config
4. **Maintain your repository:** Keep synchronized with upstream security updates

See [ARCHITECTURE.md](../ARCHITECTURE_COMPLETE.md) for build infrastructure details.

---

### Q: What is the minimum hardware for LTS?

**A:**

| Requirement | Minimum | Recommended | Enterprise |
|-------------|---------|-------------|-----------|
| **CPU** | 2 cores | 4 cores | 8+ cores |
| **RAM** | 4 GB | 8 GB | 16+ GB |
| **Storage** | 20 GB | 50 GB | 100+ GB (SSD) |
| **Network** | 100 Mbps | 1 Gbps | 10+ Gbps |

Fedora-Pop LTS is lightweight enough to run on 2-core VMs, desktops, laptops, and servers.

---

### Q: How often are updates released?

**A:** Updates follow this schedule:

- **Security updates:** As needed (usually weekly)
- **Stability patches:** Monthly cycle
- **Kernel updates:** Every 2-4 weeks (security focus)
- **Feature updates:** None during LTS window (locked to Fedora 45)

Check updates:
```bash
sudo dnf check-update
```

---

## Additional Resources

- **Build Guide:** [QUICK_START_BUILD.md](../QUICK_START_BUILD.md)
- **Comparison with Other Distros:** [COMPREHENSIVE_LINUX_COMPARISON.md](../COMPREHENSIVE_LINUX_COMPARISON.md)
- **Architecture:** [ARCHITECTURE_COMPLETE.md](../../ARCHITECTURE_COMPLETE.md)
- **Security Hardening:** [SECURITY_HARDENING.md](../SECURITY_HARDENING.md)
- **Troubleshooting:** [TROUBLESHOOTING.md](../TROUBLESHOOTING.md)

---

## Document History

| Date | Version | Changes |
|------|---------|---------|
| 2024-11-30 | 1.0 | Initial release for Fedora-Pop LTS Edition |

---

**Last Updated:** 2024-11-30  
**Maintained By:** Fedora-Pop Development Team  
**License:** Creative Commons Attribution 4.0 International  
**Contact:** support@fedora-pop.org

