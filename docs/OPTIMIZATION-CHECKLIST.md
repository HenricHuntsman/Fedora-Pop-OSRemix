# Fedora-Pop Performance Optimization Checklist

**Purpose:** Comprehensive list of 50+ optimization techniques with implementation status, tradeoffs, and customization options.

**How to use this checklist:**
- ✓ = Applied by default
- ○ = Optional / disabled by default  
- ⚠ = Requires testing or carries tradeoffs
- ✗ = Not recommended or deprecated

---

## Table of Contents

1. [Kernel & Boot Parameters](#kernel--boot-parameters)
2. [System Services](#system-services)
3. [I/O Optimization](#io-optimization)
4. [Memory Management](#memory-management)
5. [Filesystem Optimization](#filesystem-optimization)
6. [Network Configuration](#network-configuration)
7. [Desktop Environment](#desktop-environment)
8. [Package Management](#package-management)
9. [Advanced Tuning](#advanced-tuning)
10. [Measurement & Validation](#measurement--validation)

---

## Kernel & Boot Parameters

### Kernel Compilation

| # | Technique | Status | Tradeoff | Notes |
|---|-----------|--------|----------|-------|
| 1.1 | Disable Spectre/Meltdown mitigations | ○ | Security vs Speed | Use only on isolated systems; loses ~5% security hardening |
| 1.2 | Optimize CPU frequency | ✓ | Minor | Use `intel_pstate` with `performance` or `schedutil` |
| 1.3 | Disable unnecessary CPU features | ○ | Compatibility | Disable: HyperThreading (if unused), TSX |
| 1.4 | Kernel preemption: PREEMPT_NONE | ✓ | Latency | Good for throughput, reduces boot latency |
| 1.5 | Optimize timer frequency | ✓ | Precision | Set to 100Hz (down from 1000Hz) for less overhead |
| 1.6 | Compile kernel for target CPU | ○ | Distribution | Use `-march=native` only on local builds |
| 1.7 | Disable unused subsystems | ✓ | Features | Disable: audit, tracing, debuginfo |
| 1.8 | Use `nohz=off` parameter | ✓ | Precision | Reduces timer interrupt overhead |
| 1.9 | Use `nohz_full` for performance cores | ⚠ | Complexity | Advanced: dedicate cores to applications |
| 1.10 | Optimize RCU parameters | ⚠ | Latency | Use `rcu_nocbs` for dedicated cores |

### GRUB & Bootloader

| # | Technique | Status | Tradeoff | Notes |
|---|-----------|--------|----------|-------|
| 2.1 | Optimize GRUB timeout | ✓ | UX | Set to 1-2 seconds instead of 5 |
| 2.2 | Use quiet/loglevel boot | ✓ | Debuggability | Hides boot messages; still logged to journal |
| 2.3 | Disable SELinux in bootloader | ○ | Security | Only if SELinux causes delays (~0.3s) |
| 2.4 | Use EFI directly (no BIOS) | ✓ | Compatibility | Native UEFI systems boot faster |
| 2.5 | Enable UEFI fastboot | ✓ | Compatibility | Store UEFI state between boots |

### Kernel Parameters

| # | Technique | Status | Tradeoff | Notes |
|---|-----------|--------|----------|-------|
| 3.1 | `mitigations=off` | ○ | Security | Disables Spectre/Meltdown fixes (~3-5% speed) |
| 3.2 | `nohz=off` | ✓ | Precision | Reduces timer overhead |
| 3.3 | `skew_tick=1` | ✓ | Precision | Skew timer ticks for better distribution |
| 3.4 | `raid=noautodetect` | ✓ | Features | Disable RAID auto-detect (saves ~0.5s) |
| 3.5 | `ipv6.disable=1` | ○ | Compatibility | Disable IPv6 if not needed (~0.3s) |
| 3.6 | `nomodules` | ✗ | Features | Breaks most systems; don't use |
| 3.7 | `preload_modules=` | ⚠ | Convenience | Pre-load modules in initramfs |
| 3.8 | `i915.fastboot=1` (Intel GPU) | ○ | Firmware | Skip GPU firmware loading (~0.5-1s) |
| 3.9 | `amdgpu.gpu_recovery=0` (AMD GPU) | ○ | Features | May break crash recovery |
| 3.10 | `nomce` (disable MCE) | ○ | Reliability | Disables machine check exceptions (~0.1s) |

---

## System Services

### Service Disabling

| # | Technique | Status | Safety | Performance Gain | Notes |
|---|-----------|--------|--------|-----------------|-------|
| 4.1 | Disable avahi-daemon.service | ✓ | Safe | 0.3-0.5s | mDNS; needed only for .local name resolution |
| 4.2 | Disable cups.service | ✓ | Safe | 0.4-0.6s | Printing; not needed in live/minimal |
| 4.3 | Disable cups-browsed.service | ✓ | Safe | 0.2-0.3s | Printer browsing |
| 4.4 | Disable iscsid.service | ✓ | Safe | 0.2-0.3s | iSCSI; specialized storage only |
| 4.5 | Disable multipathd.service | ✓ | Safe | 0.3-0.4s | Multipath SCSI; not in live environment |
| 4.6 | Disable fcoe.service | ✓ | Safe | 0.1-0.2s | Fibre Channel; specialized storage |
| 4.7 | Disable ModemManager.service | ✓ | Safe | 0.2-0.3s | Mobile broadband; rarely used in live |
| 4.8 | Disable bluetooth.service | ⚠ | Conditional | 0.3-0.5s | Safe if no Bluetooth devices needed |
| 4.9 | Disable NetworkManager-wait-online.service | ✓ | Safe | 10-30s | Don't wait for network; it's unreliable |
| 4.10 | Disable systemd-networkd.service | ✓ | Safe | 0.2-0.3s | Use NetworkManager instead |
| 4.11 | Disable firewalld.service | ⚠ | Safety-tradeoff | 0.5-1s | Needed for security; use firewall-cmd instead |
| 4.12 | Disable audit.service | ○ | Safety-tradeoff | 0.5-1s | Needed for compliance; disable only if not required |
| 4.13 | Disable selinux policies | ○ | Safety-tradeoff | 1-2s | Needed for hardening; set to permissive instead |
| 4.14 | Disable tracker-miner.service | ✓ | Safe | 1-2s | File indexing; not needed in live |
| 4.15 | Disable evolution-data-server | ✓ | Safe | 0.5-1s | Email indexing; not needed in minimal |

### Service Optimization

| # | Technique | Status | Complexity | Notes |
|---|-----------|--------|-----------|-------|
| 5.1 | Enable socket activation | ✓ | High | Start services only when needed |
| 5.2 | Reduce service dependencies | ✓ | High | Parallelize startup |
| 5.3 | Use service timeouts | ✓ | Medium | Kill hung services after 90s |
| 5.4 | Configure service type | ⚠ | Medium | Use `Type=notify` for faster startup |
| 5.5 | Use systemd user sessions | ○ | Medium | Faster user service startup |

---

## I/O Optimization

### I/O Scheduler Selection

| # | Technique | Storage | Status | Gain | Notes |
|---|-----------|---------|--------|------|-------|
| 6.1 | Use `mq-deadline` for SSD | SSD | ✓ | 10-15% | Good balance of latency and throughput |
| 6.2 | Use `none` (noop) for NVMe | NVMe | ✓ | 15-20% | Minimal overhead; NVMe handles scheduling |
| 6.3 | Use `kyber` for high-perf storage | NVMe/HDD | ○ | 10-15% | Good for mixed workloads |
| 6.4 | Disable I/O scheduling | ○ | 5-10% | Very aggressive; may hurt latency |

### Storage Configuration

| # | Technique | Status | Tradeoff | Notes |
|---|-----------|--------|----------|-------|
| 7.1 | Increase read-ahead | ✓ | Memory | Helps boot I/O; default 128KB → 1-2MB |
| 7.2 | Increase queue depth | ○ | Latency | For high-performance storage |
| 7.3 | Use RAID0 for speed | ○ | Reliability | Great speed; loss of reliability |
| 7.4 | Enable NCQ on SATA | ✓ | Automatic | Improves disk utilization |
| 7.5 | Optimize partition alignment | ✓ | Setup | Improves SSD performance |

### Filesystem Tuning

| # | Technique | Filesystem | Status | Gain | Notes |
|---|-----------|-----------|--------|------|-------|
| 8.1 | Use ext4 with `notime` | ext4 | ✓ | 5-10% | Don't update access time |
| 8.2 | Use ext4 with `commit=60` | ext4 | ✓ | 5% | Longer journal commit interval |
| 8.3 | Disable ext4 barriers | ○ | Safety | 5-10% | Loss of data safety; not recommended |
| 8.4 | Use BTRFS with compression | BTRFS | ○ | 10-15% | Great for boot; minor CPU overhead |
| 8.5 | Use squashfs for ISO | squashfs | ✓ | 40-50% | Much smaller ISO; read-only |
| 8.6 | XZ compression for squashfs | squashfs | ✓ | 30% | Excellent compression ratio (~2.5GB → 1.5GB) |

---

## Memory Management

### Swappiness & VM Tuning

| # | Technique | Status | Setting | Notes |
|---|-----------|--------|---------|-------|
| 9.1 | Optimize vm.swappiness | ✓ | 10 | Avoid swap until 90% full (down from 60) |
| 9.2 | Increase file-max | ✓ | 4194304 | Allow more file handles |
| 9.3 | Increase max_map_count | ✓ | 262144 | Required for NVIDIA CUDA |
| 9.4 | Optimize dirty ratio | ✓ | 10/5 | Flush cache more aggressively |
| 9.5 | Disable swap entirely | ○ | 0 | Performance boost; risk of OOM |
| 9.6 | Use zstd compression for swap | ⚠ | High | Faster swap I/O if needed |

### Memory Allocation

| # | Technique | Status | Tradeoff | Notes |
|---|-----------|--------|----------|-------|
| 10.1 | Reduce reserved memory | ✓ | 10% | Lower kernel memory reservation |
| 10.2 | Disable huge pages | ✓ | Latency | Reduces memory overhead |
| 10.3 | Enable transparent huge pages | ⚠ | Latency | Better for large workloads; worse for boot |
| 10.4 | Optimize kernel memory pools | ⚠ | Complex | Requires kernel rebuilding |

---

## Filesystem Optimization

### Mount Options

| # | Technique | Status | Filesystem | Notes |
|---|-----------|--------|-----------|-------|
| 11.1 | `noatime` | ✓ | ext4/BTRFS | Don't update access time (5-10% faster) |
| 11.2 | `nodiratime` | ✓ | ext4/BTRFS | Don't update directory access time |
| 11.3 | `relatime` | ✓ | ext4/BTRFS | Update access time only if older than mtime |
| 11.4 | `noinit_itable` | ○ | ext4 | Skip inode table initialization (~0.5-1s) |
| 11.5 | `commit=60` | ✓ | ext4 | Longer journal commit interval |
| 11.6 | `discard` (TRIM) | ⚠ | SSD | Good for maintenance; impacts boot speed |
| 11.7 | `compress=zstd` | ○ | BTRFS | Compression for smaller root FS |

---

## Network Configuration

### Boot Network

| # | Technique | Status | Safety | Gain | Notes |
|---|-----------|--------|--------|------|-------|
| 12.1 | Don't wait for network.target | ✓ | Safe | 10-30s | Network is not needed for boot |
| 12.2 | Reduce DHCP timeout | ✓ | Safe | 1-5s | Use 5-10s instead of 30s |
| 12.3 | Use static IP for live boot | ○ | Convenience | 5-10s | Faster than DHCP |
| 12.4 | Disable IPv6 if not needed | ○ | Compatibility | 1-2s | Use `ipv6.disable=1` |
| 12.5 | Use systemd-resolved | ✓ | Automatic | 2-3% | Faster DNS caching |

---

## Desktop Environment

### GNOME Optimization

| # | Technique | Status | Tradeoff | Gain | Notes |
|---|-----------|--------|----------|------|-------|
| 13.1 | Disable GNOME extensions | ✓ | Features | 10-15% | Keep only essential extensions |
| 13.2 | Use GNOME Shell with minimal theme | ✓ | Aesthetics | 5-10% | Lightweight theme |
| 13.3 | Disable Animation | ○ | UX | 10-15% | No transition animations |
| 13.4 | Use Wayland instead of X11 | ⚠ | Stability | 5-10% | Faster; still beta for some GPUs |
| 13.5 | Disable font smoothing | ○ | Aesthetics | 1-2% | Minimal impact |
| 13.6 | Reduce dpi scaling | ○ | Accessibility | 2-5% | Minor impact |
| 13.7 | Disable GNOME Software | ✓ | Features | 2-3% | Use DNF instead |
| 13.8 | Use alternative DE (XFCE) | ○ | Aesthetics | 30-50% | Much lighter; loses GNOME integration |

### Session Services

| # | Technique | Status | Safety | Gain | Notes |
|---|-----------|--------|--------|------|-------|
| 14.1 | Disable tracker-miner | ✓ | Safe | 1-2s | File indexing not needed in live |
| 14.2 | Disable evolution-data-server | ✓ | Safe | 0.5-1s | Email indexing not needed |
| 14.3 | Disable dconf-service | ⚠ | Features | 0.1-0.2s | Configuration service |
| 14.4 | Disable geolocation | ○ | Privacy | 0.1-0.2s | Minor impact |

---

## Package Management

### DNF Optimization

| # | Technique | Status | Tradeoff | Notes |
|---|-----------|--------|----------|-------|
| 15.1 | Parallel downloads | ✓ | Network | Speed up package installation |
| 15.2 | Enable delta RPM | ○ | Download | Smaller updates; more CPU on install |
| 15.3 | Use aggressive compression | ✓ | Build time | Smaller package sizes (~10%) |

### Minimal Package Set

| # | Technique | Status | Safety | Size Gain | Notes |
|---|-----------|--------|--------|-----------|-------|
| 16.1 | Remove debuginfo packages | ✓ | Safe | 100-200MB | Not needed in live |
| 16.2 | Remove documentation | ✓ | Safe | 150-250MB | Keep only README files |
| 16.3 | Remove man pages | ✓ | Convenience | 50-100MB | Available via web |
| 16.4 | Remove extra localization | ✓ | UX | 100-150MB | Keep only en_US |
| 16.5 | Remove extra fonts | ✓ | Aesthetics | 50-100MB | Keep essentials: Dejavu, Liberation |
| 16.6 | Remove extra themes | ✓ | Aesthetics | 30-50MB | Keep only Adwaita |
| 16.7 | Remove extra icons | ✓ | Aesthetics | 20-50MB | Keep only Adwaita icons |

---

## Advanced Tuning

### CPU Frequency Scaling

| # | Technique | Status | Tradeoff | Notes |
|---|-----------|--------|----------|-------|
| 17.1 | Use `intel_pstate` | ✓ | Automatic | Faster than acpi-cpufreq |
| 17.2 | Set governor to `performance` | ○ | Power | Maximize CPU speed during boot |
| 17.3 | Set governor to `schedutil` | ✓ | Power | Automatic, kernel-guided scaling |
| 17.4 | Disable power management during boot | ⚠ | Power | Use GRUB parameter `amd_pstate=disabled` |

### Real-time Kernel

| # | Technique | Status | Tradeoff | Gain | Notes |
|---|-----------|--------|----------|------|-------|
| 18.1 | Use PREEMPT_RT kernel | ⚠ | Features | 5-10% | Low latency; some devices incompatible |
| 18.2 | Use kernel with low-latency | ⚠ | Features | 10-15% | Good for games/streaming |

### Module Pre-loading

| # | Technique | Status | Complexity | Gain | Notes |
|---|-----------|--------|-----------|------|-------|
| 19.1 | Pre-load GPU driver in initramfs | ⚠ | High | 1-2s | Faster GPU initialization |
| 19.2 | Compile GPU driver into kernel | ⚠ | High | 1-2s | Faster but loses modularity |
| 19.3 | Pre-load network drivers | ⚠ | High | 0.5-1s | Good if network boot needed |

### Profiling & Analysis

| # | Technique | Status | Complexity | Notes |
|---|-----------|--------|-----------|-------|
| 20.1 | Use systemd-analyze | ✓ | Easy | Analyze boot sequence |
| 20.2 | Use perf recording | ⚠ | Medium | Detailed performance profiling |
| 20.3 | Use flamegraph | ⚠ | High | Visual boot timeline |
| 20.4 | Use strace for service analysis | ⚠ | High | Detailed system call tracing |

---

## Measurement & Validation

### Before-After Comparison

| # | Metric | Method | Target |
|---|--------|--------|--------|
| 21.1 | Boot time | `systemd-analyze` | 20.7s → 15.5s (25%) |
| 21.2 | Service startup | `systemd-analyze blame` | Identify top 5 slowest |
| 21.3 | Memory usage | `free -h` | 600MB → 400MB (33%) |
| 21.4 | ISO size | `du -h *.iso` | 2.5GB → 1.8GB (28%) |

### Validation Checklist

- [ ] Boot completes without errors
- [ ] Desktop is responsive
- [ ] All hardware detected (GPU, network, audio)
- [ ] GPU drivers loaded
- [ ] No journal errors (check `journalctl -b`)
- [ ] Services starting correctly (check `systemctl status`)
- [ ] Network connectivity works
- [ ] Audio output works
- [ ] Input devices (mouse, keyboard) work
- [ ] No security warnings from SELinux

### Regression Testing

- [ ] Can still install to disk
- [ ] Installer works correctly
- [ ] Installed system boots normally
- [ ] AI/ML tools still work
- [ ] Gaming functionality preserved
- [ ] Development tools functional

---

## Implementation Strategy

### Quick Start (Phase 1: 2 hours)

Apply these for immediate gains (~25% faster boot):

```bash
# 1. Run optimization script
sudo bash scripts/optimize-performance.sh

# 2. Disable unnecessary services (covered by script)

# 3. Reboot and measure
systemd-analyze
```

**Expected improvement:** 20.7s → 15.5s

### Full Optimization (Phase 2: 1-2 weeks)

Apply Phase 1 + these techniques:

- Optimize kickstart with minimal packages
- Aggressive squashfs compression
- Socket activation for services
- GNOME extensions optimization
- Rebuild ISO with new kickstart

**Expected improvement:** 15.5s → 10s

### Advanced Optimization (Phase 3+: 2-4 weeks)

Add these for marginal gains:

- Custom boot splash
- Kernel recompilation for target CPU
- PREEMPT kernel
- Module pre-loading
- System tuning per use-case

**Expected improvement:** 10s → 6-7s

---

## Performance vs. Features Matrix

| Feature | Speed Impact | Safety Impact | Recommended |
|---------|-------------|-------------|------------|
| Disable Spectre mitigations | High (↓3-5%) | High | ✗ No |
| Disable audit service | Medium (↓1-2%) | Medium | ⚠ Optional |
| Disable SELinux | Medium (↓1-2%) | High | ✗ No |
| Disable Bluetooth | Low (↓0.3%) | None | ✓ Yes |
| Disable printing | Low (↓0.4%) | None | ✓ Yes |
| Disable IPv6 | Low (↓0.3%) | None | ⚠ Optional |
| Minimal packages | High (↓28%) | Low | ✓ Yes |
| Aggressive compression | Very High (↓40%) | None | ✓ Yes |
| NVMe scheduler | Medium (↓15%) | None | ✓ Yes |
| GNOME tweaks | Low (↓10%) | Low | ✓ Yes |

---

## Customization for Use Cases

### Gaming System

**Apply these techniques:**
- Keep all GPU optimizations ✓
- Disable power management ○
- Use PREEMPT kernel ⚠
- Enable high CPU frequency ○
- Disable Wayland (if issues) ⚠

**Skip these:**
- Aggressive package removal (keep games)
- Memory optimization

### AI/ML Development

**Apply these techniques:**
- Keep CUDA/tensorrt ✓
- Enable all developer tools ✓
- Use PREEMPT_RT kernel ⚠
- Skip package removal for dev tools

**Skip these:**
- Remove -devel packages
- Minimal GUI

### Minimal Workstation

**Apply these techniques:**
- Aggressive package removal ✓
- Use minimal DE (XFCE) ○
- Remove all documentation ✓
- Minimal localization ✓
- Headless option available ○

**Include:**
- All optimization techniques
- SSH server by default
- Python for automation

### Live Demo System

**Apply these techniques:**
- Fast boot (all Phase 1) ✓
- Minimal ISO (~1.5GB) ✓
- Remove network wait ✓
- Pre-load demos in RAM ○

**Don't include:**
- Installer optimization (not needed)
- Heavy packages (unless demoed)

---

## Troubleshooting Guide

### Broken Boot

**If system won't boot after optimization:**

```bash
# 1. Boot with grub entry "recovery" or use boot media
# 2. Mount root filesystem
# 3. Check dmesg for errors
# 4. Review recent changes (check /var/log/dnf.log)
# 5. Restore from backup (if available)
# 6. Remove problematic optimization
```

### High CPU Usage After Optimization

**Likely causes:**
- I/O scheduler causing excessive disk activity
- Memory pressure causing swapping
- CPU frequency scaling issues

**Solution:**
```bash
# Check I/O wait time
iostat 1

# Check memory usage
free -h
watch -n 1 'ps aux --sort=-%mem | head'

# Review systemd-analyze output
systemd-analyze blame
```

### Services Failing to Start

**Solution:**
```bash
# Check failed services
systemctl list-units --state=failed

# View service status
systemctl status service-name

# Check service logs
journalctl -u service-name -n 50
```

---

## References & Resources

- [Fedora Performance Tuning Guide](https://docs.fedoraproject.org/en-US/)
- [systemd Boot Performance](https://systemd.io/BOOTUP/)
- [I/O Scheduler Comparison](https://docs.kernel.org/block/io_schedulers.html)
- [Kernel Boot Parameters](https://www.kernel.org/doc/html/latest/admin-guide/kernel-parameters.html)

---

**Last Updated:** 2024-12-06  
**Version:** 1.0  
**Status:** Active  
**Maintainer:** Fedora-Pop Optimization Team
