#!/bin/bash
# Fedora Pop!_OS Remix - Enterprise Kernel Hardening Script
# Applies security-critical kernel parameters and mitigations
# Requires: root privileges

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $*"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $*"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $*"
}

# Verify running as root
if [[ $EUID -ne 0 ]]; then
   log_error "This script must be run as root"
   exit 1
fi

log_info "Starting Enterprise Kernel Hardening..."

# =============================================================================
# 1. Kernel Boot Parameters Configuration
# =============================================================================

GRUB_CFG="/etc/default/grub"
KERNEL_PARAMS=(
    "slab_nomerge"              # Prevent slab merging (Heap exploitation mitigation)
    "pti=on"                    # Page Table Isolation (Meltdown mitigation)
    "kpti=on"                   # Kernel Page Table Isolation (alternative syntax)
    "slub_debug=FZ"             # Heap hardening
    "iommu=force"               # Force IOMMU (I/O isolation)
    "iommu.strict=1"            # Enforce strict IOMMU mode
    "init_on_alloc=1"           # Initialize heap allocations (clear memory)
    "init_on_free=1"            # Initialize freed memory
    "page_alloc.shuffle=1"      # Randomize page allocator
    "randomize_kstack_offset=1" # Randomize kernel stack offset
    "lockdown=integrity"        # Kernel lockdown (integrity mode)
    "apparmor=1"                # Enable AppArmor
    "selinux=0"                 # Disable SELinux (AppArmor is primary)
    "printk.devkmsg=on"         # Kernel message logging
    "mitigations=auto,nosmt"    # CPU mitigations: Spectre/Meltdown, disable SMT
    "debugfs=no-mount"          # Disable debugfs mounting
    "module.sig_enforce=1"      # Enforce module signature verification
    "efi=disable_early_pci_dma" # Disable early PCI DMA for IOMMU protection
    "quiet"                     # Quiet boot
    "splash"                    # Boot splash
)

log_info "Configuring kernel boot parameters in ${GRUB_CFG}..."

if [[ -f "$GRUB_CFG" ]]; then
    # Create backup
    cp "$GRUB_CFG" "${GRUB_CFG}.bak.$(date +%s)"
    
    # Remove existing GRUB_CMDLINE_LINUX_DEFAULT if it exists
    if grep -q "^GRUB_CMDLINE_LINUX_DEFAULT=" "$GRUB_CFG"; then
        sed -i '/^GRUB_CMDLINE_LINUX_DEFAULT=/d' "$GRUB_CFG"
    fi
    
    # Build kernel params string
    PARAMS_STRING=$(IFS=' '; echo "${KERNEL_PARAMS[*]}")
    
    # Add new GRUB_CMDLINE_LINUX_DEFAULT
    echo "GRUB_CMDLINE_LINUX_DEFAULT=\"${PARAMS_STRING}\"" >> "$GRUB_CFG"
    
    log_info "Kernel parameters added to GRUB configuration"
else
    log_warn "GRUB configuration file not found at ${GRUB_CFG}"
fi

# =============================================================================
# 2. CPU Mitigations and Spectre/Meltdown Protection
# =============================================================================

log_info "Configuring CPU mitigations..."

# Create systemd-sysctl configuration
cat > /etc/sysctl.d/99-kernel-hardening.conf << 'EOF'
# Fedora Pop!_OS Remix - Enterprise Kernel Hardening
# CPU and Memory Protection

# CPU Mitigations
kernel.kptr_restrict = 2
kernel.dmesg_restrict = 1
kernel.printk = 3 3 3 3
kernel.unprivileged_bpf_disabled = 1
kernel.unprivileged_userns_clone = 0

# Memory Protection
vm.mmap_min_addr = 65536
vm.panic_on_oom = 0
vm.overcommit_memory = 1
vm.overcommit_ratio = 50
vm.oom_dump_tasks = 1

# Restrict kernel module loading
kernel.modules_disabled = 1

# Restrict access to kernel logs
kernel.sysrq = 0

# Restrict ptrace scope
kernel.yama.ptrace_scope = 2

# Disable kexec (kernel execution)
kernel.kexec_load_disabled = 1

# Restrict /proc access
kernel.hidepid = 2
fs.suid_dumpable = 0

# Magic SysRq key - disabled
kernel.sysrq = 0

# Restrict access to kernel pointers
kernel.perf_event_paranoid = 3

# Core dump restrictions
fs.suid_dumpable = 0

# Restrict access to /proc/sysrq-trigger
kernel.sysrq = 0

# TCP hardening
net.ipv4.tcp_syncookies = 1
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.default.accept_source_route = 0
net.ipv6.conf.all.accept_redirects = 0
net.ipv6.conf.default.accept_redirects = 0
net.ipv6.conf.all.accept_source_route = 0
net.ipv6.conf.default.accept_source_route = 0
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv4.icmp_ignore_bogus_error_responses = 1

# ASLR
kernel.randomize_va_space = 2

# Restrict access to kernel symbols
kernel.kptr_restrict = 2

# File system hardening
fs.protected_symlinks = 1
fs.protected_hardlinks = 1
fs.protected_fifos = 2
fs.protected_regular = 2

# Restrict /dev/mem and /dev/kmem access
dev.mem.restricted = 1

# Restrict /proc access to current user
kernel.hidepid = 2
EOF

sysctl -p /etc/sysctl.d/99-kernel-hardening.conf
log_info "Kernel sysctl hardening parameters applied"

# =============================================================================
# 3. Disable Unnecessary Kernel Modules
# =============================================================================

log_info "Disabling unnecessary kernel modules..."

MODULES_TO_DISABLE=(
    "bluetooth"           # Bluetooth (disable if not needed)
    "firewire"            # FireWire (DMA attack vector)
    "thunderbolt"         # Thunderbolt (DMA attack vector)
    "can"                 # CAN bus (automotive, rarely needed)
    "dccp"                # DCCP protocol (rarely used, potential DoS)
    "sctp"                # SCTP protocol (rarely used)
    "rds"                 # RDS protocol (rarely used)
    "tipc"                # TIPC protocol (rarely used)
)

MODPROBE_DIR="/etc/modprobe.d"
mkdir -p "$MODPROBE_DIR"

for module in "${MODULES_TO_DISABLE[@]}"; do
    if ! grep -q "^blacklist $module" "$MODPROBE_DIR/hardening-disable-modules.conf" 2>/dev/null; then
        echo "blacklist $module" >> "$MODPROBE_DIR/hardening-disable-modules.conf"
        log_info "Blacklisted kernel module: $module"
    fi
done

# Install options for modules (disable execution)
cat > "$MODPROBE_DIR/hardening-module-options.conf" << 'EOF'
# Disable kernel module execution
install dccp /bin/true
install sctp /bin/true
install rds /bin/true
install tipc /bin/true
install can /bin/true
install thunderbolt /bin/true
install firewire /bin/true
EOF

log_info "Kernel module hardening rules installed"

# =============================================================================
# 4. Configure secureboot and kernel module signing
# =============================================================================

log_info "Verifying Secure Boot and module signing configuration..."

# Check if Secure Boot is enabled (optional for security monitoring)
secureboot_var_files=(/sys/firmware/efi/vars/SecureBoot-*/data)
if [[ -f "${secureboot_var_files[0]}" ]]; then
    if [[ $(od -An -tx1 "${secureboot_var_files[0]}" | tr -d ' ' | tail -c 1) == "01" ]]; then
        log_info "Secure Boot is enabled"
    else
        log_warn "Secure Boot is not enabled - recommended for security"
    fi
else
    log_warn "UEFI environment not detected or Secure Boot unavailable"
fi

# =============================================================================
# 5. File Descriptor and Resource Limits
# =============================================================================

log_info "Configuring resource limits..."

cat > /etc/security/limits.d/99-hardening.conf << 'EOF'
# Fedora Pop!_OS Remix - Enterprise Security Limits

# Core dumps
* hard core 0
* soft core 0

# File descriptors
* hard nofile 65535
* soft nofile 65535

# Max processes
* hard nproc 65535
* soft nproc 65535

# Max locked memory (for crypto operations)
* hard memlock unlimited
* soft memlock unlimited

# Real-time priority (restrict)
* hard rtprio 0
* soft rtprio 0

# Max msgqueue
* hard msgqueue unlimited
* soft msgqueue unlimited
EOF

log_info "Resource limits configured"

# =============================================================================
# 6. Summary and Next Steps
# =============================================================================

log_info "=================================="
log_info "Kernel Hardening Configuration Complete"
log_info "=================================="
log_info ""
log_info "Applied configurations:"
log_info "  ✓ Kernel boot parameters (slab_nomerge, pti, iommu, etc.)"
log_info "  ✓ CPU mitigations (Spectre/Meltdown)"
log_info "  ✓ Memory protection and ASLR"
log_info "  ✓ Kernel module blacklisting"
log_info "  ✓ Sysctl hardening parameters"
log_info "  ✓ Resource limits"
log_info ""
log_warn "ACTION REQUIRED:"
log_warn "  1. Regenerate GRUB configuration:"
log_warn "     grub2-mkconfig -o /boot/grub2/grub.cfg"
log_warn "  2. Reboot system to apply kernel boot parameters:"
log_warn "     systemctl reboot"
log_warn "  3. Verify hardening after reboot:"
log_warn "     scripts/security-verify.sh"
log_info ""
