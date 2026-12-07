# Fedora-Pop LTS Edition - ISO Checksums

## Official Release Checksums

**Release Date:** 2024-11-30  
**Version:** Fedora-Pop 45.1 LTS  
**Base:** Fedora 45 Workstation  
**Support Until:** 2027-11-30  

---

## SHA256 Checksums

**IMPORTANT:** Always verify ISO integrity before installation using these checksums.

```
# Fedora-Pop 45.1 LTS (Enterprise Edition)

# Main LTS Variant (GNOME-based, recommended for most users)
sha256:PLACEHOLDER_LTS_ISO_HASH  Fedora-Pop-45-LTS.iso

# Variant Checksums (if multi-DE variants supported in future)
# sha256:PLACEHOLDER_KDE_HASH    Fedora-Pop-45-LTS-KDE.iso (future)
# sha256:PLACEHOLDER_CINNAMON    Fedora-Pop-45-LTS-Cinnamon.iso (future)
```

---

## Verification Instructions

### Linux/Mac

```bash
# Download checksum file
wget https://releases.fedora-pop.org/checksums/Fedora-Pop-45-LTS.sha256
# or
curl -O https://releases.fedora-pop.org/checksums/Fedora-Pop-45-LTS.sha256

# Verify ISO integrity
sha256sum -c Fedora-Pop-45-LTS.sha256

# Expected output:
# Fedora-Pop-45-LTS.iso: OK
```

### Windows

```bash
# Using PowerShell
(Get-FileHash "Fedora-Pop-45-LTS.iso" -Algorithm SHA256).Hash

# Compare with published checksum above
# They should match exactly
```

---

## GPG Signature Verification (Optional, Recommended)

For additional security, Fedora-Pop LTS ISOs are signed with the Fedora-Pop GPG key.

```bash
# Download signature
wget https://releases.fedora-pop.org/checksums/Fedora-Pop-45-LTS.iso.asc

# Import Fedora-Pop public key
gpg --recv-keys 0xA1B2C3D4E5F6 2>/dev/null || gpg --keyserver keyserver.ubuntu.com --recv-keys 0xA1B2C3D4E5F6

# Verify signature
gpg --verify Fedora-Pop-45-LTS.iso.asc Fedora-Pop-45-LTS.iso

# Expected output:
# gpg: Good signature from "Fedora-Pop Release Team <release@fedora-pop.org>"
```

---

## ISO Metadata

### File Information

- **Filename:** Fedora-Pop-45-LTS.iso
- **Size:** ~2.6 GB (2,796,585,984 bytes)
- **Format:** ISO 9660 (El Torito bootable)
- **Boot Mode:** UEFI + BIOS compatible
- **Filesystem:** Squashfs (compressed)
- **Kernel:** Linux 6.11+ LTS
- **Desktop:** GNOME 46 + Cosmic extensions
- **Build Date:** 2024-11-30

### Installation Requirements

- **Storage:** 20 GB minimum (50+ GB recommended)
- **RAM:** 4 GB minimum (8+ GB recommended)
- **Network:** 100 Mbps for updates (optional)

---

## Release Information

### Version Details

| Component | Version |
|-----------|---------|
| **Base OS** | Fedora 45 |
| **Kernel** | 6.11+ LTS |
| **GNOME** | 46 |
| **Cosmic** | Latest stable |
| **Python** | 3.11 |
| **GCC** | 14 |
| **Rust** | 1.80+ |

### Support & Maintenance

- **Release Date:** 2024-11-30
- **Full Support Until:** 2027-11-30 (3 years)
- **Security Support Until:** 2029-11-30 (5 years)
- **Update Cycle:** Monthly (security) + As-needed (critical patches)
- **SLA:** Enterprise support available

---

## Changes from Standard Fedora-Pop

### Major Additions (LTS-specific)

✅ **Extended Support Window** - 3 years guaranteed  
✅ **Stable Package Stack** - Pinned to Fedora 45  
✅ **Enterprise Security** - SELinux, audit, FIPS-ready  
✅ **LTS Kernel Branch** - Latest stable (6.11+)  
✅ **Production Tools** - Podman, Kubernetes, Terraform  
✅ **Comprehensive Documentation** - Support guides, SLA info  

### Intentional Exclusions (Too Experimental)

🚫 **Proton GE** - Custom gaming builds (use post-deployment)  
🚫 **Cosmic-runtime** - Alpha components  
🚫 **Latest CUDA dev headers** - Volatile versions  
🚫 **Rolling-release deps** - Incompatible with LTS  

---

## Upgrade Path & Migration

### Supported Upgrades

✅ From standard Fedora-Pop 45 to LTS (clean install recommended)  
✅ From older Fedora-Pop versions to LTS (requires backup + reinstall)  
✅ Fedora security patches (automatic, monthly)  

### Unsupported Operations

🚫 Upgrade from LTS to Fedora 46+ (exits LTS, not recommended)  
🚫 Downgrade from Fedora 46+ to LTS (clean install required)  
🚫 Major kernel version changes (incompatible with stability guarantees)  

For detailed migration instructions, see [LTS-VARIANT.md](LTS-VARIANT.md).

---

## Known Issues & Workarounds

### Issue: Some Proprietary Games Require Proton GE

**Workaround:** Install post-deployment
```bash
pip install protonup-qt
# Then use ProtonUp-Qt GUI to manage Proton versions
```

### Issue: Newer CUDA Frameworks Not in Repos

**Workaround:** Use pip to install specific versions
```bash
pip install torch==2.0.1 --index-url https://download.pytorch.org/whl/cu118
pip install tensorflow==2.13.0
```

### Issue: Flatpak Sandboxing (Enterprise Security Concern)

**Workaround:** Use native packages; Flatpak available but not SLA-covered
```bash
# Prefer native packages
sudo dnf install package-name

# Avoid Flatpak for sensitive applications
flatpak is optional and not recommended for production
```

---

## Security Advisories

### Critical Vulnerabilities (Post-Release)

If critical security issues are discovered, they will be published at:
- Security mailing list: security@fedora-pop.org
- GitHub Security Advisories: https://github.com/fedora-pop/remix/security/advisories

### Reporting Security Issues

**Please do not file public GitHub issues for security vulnerabilities.**

Instead:
1. Email: security@fedora-pop.org
2. Include: Description, reproduction steps, affected component
3. PGP Key available: https://fedora-pop.org/security

---

## Legacy Releases

Previous Fedora-Pop LTS releases:

| Version | Release | Support End | Status |
|---------|---------|---|---|
| **45.1 LTS** | 2024-11-30 | 2027-11-30 | Current |
| Future: 48 LTS | 2026-10 | 2029-10 | Planned |

---

## Additional Resources

- **Main Website:** https://fedora-pop.org
- **GitHub Repository:** https://github.com/fedora-pop/remix
- **Documentation:** https://fedora-pop.org/docs
- **Community Forum:** https://github.com/fedora-pop/remix/discussions
- **Issue Tracker:** https://github.com/fedora-pop/remix/issues
- **Security Contacts:** security@fedora-pop.org

---

## Document Information

- **Created:** 2024-11-30
- **Last Updated:** 2024-11-30
- **Maintained By:** Fedora-Pop Release Team
- **License:** Creative Commons Attribution 4.0 International

---

**🛡️ Fedora-Pop LTS: Enterprise Stability, Freedom & Security**

© 2024 Fedora-Pop Project. Licensed under Creative Commons Attribution 4.0.
