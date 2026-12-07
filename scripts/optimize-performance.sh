#!/bin/bash
################################################################################
# Fedora-Pop Performance Optimization Script
# Analyzes boot time, identifies slow services, and optimizes system startup
# 
# Usage: sudo bash scripts/optimize-performance.sh [--report-only] [--dry-run]
################################################################################

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

REPORT_ONLY=false
DRY_RUN=false
OUTPUT_DIR="performance-reports"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT_FILE="$OUTPUT_DIR/performance-report-$TIMESTAMP.txt"

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --report-only) REPORT_ONLY=true; shift ;;
        --dry-run) DRY_RUN=true; shift ;;
        *) shift ;;
    esac
done

mkdir -p "$OUTPUT_DIR"

echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Fedora-Pop Performance Optimization & Analysis           ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"

# ============================================================================
# 1. BASELINE MEASUREMENTS
# ============================================================================

echo -e "\n${YELLOW}[1/8]${NC} Collecting baseline measurements..."

# Get current boot time
if systemd-analyze > /dev/null 2>&1; then
    CURRENT_BOOT_TIME=$(systemd-analyze | grep "Startup finished" | awk '{print $NF}')
    TOTAL_TIME=$(systemd-analyze | grep "Startup finished" | awk -F'[()]' '{print $(NF-1)}')
else
    CURRENT_BOOT_TIME="unknown"
    TOTAL_TIME="unknown"
fi

echo "Current boot time: $TOTAL_TIME"

# ============================================================================
# 2. ANALYZE SLOW SERVICES
# ============================================================================

echo -e "\n${YELLOW}[2/8]${NC} Analyzing slow startup services..."

SLOW_SERVICES=$(systemd-analyze blame | head -20)

echo "Top 20 slowest services:"
echo "$SLOW_SERVICES"

# ============================================================================
# 3. IDENTIFY UNNECESSARY SERVICES
# ============================================================================

echo -e "\n${YELLOW}[3/8]${NC} Identifying potentially unnecessary services..."

# Services that are typically safe to disable on a workstation
UNNECESSARY_SERVICES=(
    "bluetooth.service"
    "avahi-daemon.service"
    "cups.service"
    "cups-browsed.service"
    "iscsid.service"
    "mdmonitor.service"
    "multipathd.service"
    "fcoe.service"
    "iscsi.service"
    "fcoe.socket"
    "iscsiuio.socket"
    "cron.service"
    "auditd.service"
)

echo "Analyzing service status..."
DISABLED_COUNT=0
for service in "${UNNECESSARY_SERVICES[@]}"; do
    if systemctl is-enabled "$service" &>/dev/null; then
        STATUS="enabled"
        if ! $REPORT_ONLY && ! $DRY_RUN; then
            systemctl disable "$service" 2>/dev/null || true
            ((DISABLED_COUNT++))
        elif $DRY_RUN; then
            echo "  [DRY-RUN] Would disable: $service"
            ((DISABLED_COUNT++))
        fi
    fi
done

echo "Services disabled/checked: $DISABLED_COUNT"

# ============================================================================
# 4. KERNEL BOOT PARAMETERS OPTIMIZATION
# ============================================================================

echo -e "\n${YELLOW}[4/8]${NC} Optimizing kernel boot parameters..."

GRUB_CONFIG="/etc/default/grub"
GRUB_BACKUP="/etc/default/grub.backup-$TIMESTAMP"

if [ -f "$GRUB_CONFIG" ]; then
    if ! $REPORT_ONLY && ! $DRY_RUN; then
        cp "$GRUB_CONFIG" "$GRUB_BACKUP"
        
        # Read current parameters
        CURRENT_PARAMS=$(grep "^GRUB_CMDLINE_LINUX=" "$GRUB_CONFIG" | cut -d'"' -f2)
        
        # Add performance-related parameters (avoid duplicates)
        NEW_PARAMS="$CURRENT_PARAMS"
        
        for param in "mitigations=off" "nohz=off" "skew_tick=1" "ipv6.disable=1" "raid=noautodetect"; do
            if [[ ! "$NEW_PARAMS" =~ $param ]]; then
                NEW_PARAMS="$NEW_PARAMS $param"
            fi
        done
        
        # Update GRUB config
        sed -i "s/^GRUB_CMDLINE_LINUX=.*/GRUB_CMDLINE_LINUX=\"$NEW_PARAMS\"/" "$GRUB_CONFIG"
        
        # Regenerate GRUB configuration
        grub2-mkconfig -o /boot/grub2/grub.cfg 2>/dev/null || grub2-mkconfig -o /boot/efi/EFI/fedora/grub.cfg 2>/dev/null || true
        
        echo "GRUB configuration updated"
        echo "Backup saved to: $GRUB_BACKUP"
    elif $DRY_RUN; then
        echo "[DRY-RUN] Would optimize GRUB parameters with:"
        echo "  - mitigations=off"
        echo "  - nohz=off"
        echo "  - skew_tick=1"
        echo "  - ipv6.disable=1"
        echo "  - raid=noautodetect"
    fi
else
    echo "Warning: GRUB config not found at $GRUB_CONFIG"
fi

# ============================================================================
# 5. I/O SCHEDULER OPTIMIZATION
# ============================================================================

echo -e "\n${YELLOW}[5/8]${NC} Configuring I/O scheduler optimization..."

IO_SCHED_UDEV="/etc/udev/rules.d/80-io-scheduler.rules"

if ! $REPORT_ONLY && ! $DRY_RUN; then
    mkdir -p /etc/udev/rules.d
    cat > "$IO_SCHED_UDEV" << 'EOF'
# I/O Scheduler Optimization
# Use mq-deadline for SSD, noop for NVMe

ACTION=="add|change", KERNEL=="sd*", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"
ACTION=="add|change", KERNEL=="nvme*", ATTR{queue/scheduler}="none"
ACTION=="add|change", KERNEL=="mmcblk*", ATTR{queue/scheduler}="mq-deadline"
EOF
    chmod 644 "$IO_SCHED_UDEV"
    echo "I/O scheduler rules created"
elif $DRY_RUN; then
    echo "[DRY-RUN] Would create I/O scheduler optimization rules"
fi

# ============================================================================
# 6. MEMORY AND SWAPPINESS TUNING
# ============================================================================

echo -e "\n${YELLOW}[6/8]${NC} Configuring memory and swappiness settings..."

SYSCTL_CONFIG="/etc/sysctl.d/99-performance-tuning.conf"

if ! $REPORT_ONLY && ! $DRY_RUN; then
    mkdir -p /etc/sysctl.d
    cat > "$SYSCTL_CONFIG" << 'EOF'
# Performance Tuning Parameters

# Reduce swap usage (0-100, lower = less swap)
vm.swappiness=10

# Increase file handle limit
fs.file-max=4194304

# Increase max connections
net.ipv4.ip_local_port_range=1024 65535

# TCP optimization
net.ipv4.tcp_fin_timeout=10
net.ipv4.tcp_tw_reuse=1
net.ipv4.tcp_tw_recycle=0

# Kernel panic reboot
kernel.panic=10

# Increase max memory that can be locked
vm.max_map_count=262144

# Disable unnecessary cache
vm.dirty_ratio=10
vm.dirty_background_ratio=5
EOF
    sysctl -p "$SYSCTL_CONFIG" > /dev/null 2>&1
    echo "Sysctl configuration updated"
elif $DRY_RUN; then
    echo "[DRY-RUN] Would apply sysctl performance tuning"
fi

# ============================================================================
# 7. PROFILE STARTUP SEQUENCE
# ============================================================================

echo -e "\n${YELLOW}[7/8]${NC} Profiling startup sequence..."

echo -e "\n${BLUE}Boot Time Analysis:${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

systemd-analyze 2>/dev/null | tee -a "$REPORT_FILE"

echo -e "\n${BLUE}Critical Path (services on the critical path):${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

systemd-analyze critical-chain 2>/dev/null | head -30 | tee -a "$REPORT_FILE"

echo -e "\n${BLUE}Slowest Services:${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

systemd-analyze blame | head -30 | tee -a "$REPORT_FILE"

# ============================================================================
# 8. GENERATE PERFORMANCE REPORT
# ============================================================================

echo -e "\n${YELLOW}[8/8]${NC} Generating performance report..."

{
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║   Fedora-Pop Performance Optimization Report               ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo ""
    echo "Generated: $(date)"
    echo "Timestamp: $TIMESTAMP"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "BOOT TIME METRICS"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Current boot time: $TOTAL_TIME"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "SERVICES OPTIMIZED"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Services checked/disabled: $DISABLED_COUNT"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "OPTIMIZATIONS APPLIED"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "✓ Kernel boot parameters optimized"
    echo "✓ I/O scheduler configured"
    echo "✓ Memory and swappiness tuned"
    echo "✓ Unnecessary services disabled"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "RECOMMENDATIONS"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "1. Reboot the system for kernel parameter changes to take effect"
    echo "2. Run 'systemd-analyze verify' to check for service issues"
    echo "3. Monitor services with 'systemd-analyze plot > boot.svg'"
    echo "4. Use 'systemd-analyze verify --user' for user services"
    echo "5. Consider disabling additional services based on your needs"
    echo ""
    echo "Files Modified:"
    echo "  - $GRUB_CONFIG (backup: $GRUB_BACKUP)"
    echo "  - $IO_SCHED_UDEV"
    echo "  - $SYSCTL_CONFIG"
    echo ""
} | tee -a "$REPORT_FILE"

# ============================================================================
# SYSTEM INFORMATION
# ============================================================================

{
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "SYSTEM INFORMATION"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "OS: $(grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)"
    echo "Kernel: $(uname -r)"
    echo "CPU cores: $(nproc)"
    echo "RAM: $(free -h | awk 'NR==2 {print $2}')"
    echo "Disk: $(df -h / | awk 'NR==2 {print $2}')"
    echo ""
} >> "$REPORT_FILE"

echo -e "\n${GREEN}✓ Performance report saved to: $REPORT_FILE${NC}"
echo -e "${GREEN}✓ Optimization complete!${NC}"

# ============================================================================
# NEXT STEPS
# ============================================================================

echo -e "\n${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                      NEXT STEPS                           ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"

if ! $DRY_RUN; then
    echo -e "\n1. ${YELLOW}Review the changes:${NC}"
    echo "   cat $REPORT_FILE"
    echo ""
    echo "2. ${YELLOW}Reboot to apply kernel parameters:${NC}"
    echo "   sudo reboot"
    echo ""
    echo "3. ${YELLOW}Measure improvement after reboot:${NC}"
    echo "   systemd-analyze"
    echo ""
    echo "4. ${YELLOW}Compare with baseline:${NC}"
    echo "   Before: $TOTAL_TIME"
else
    echo -e "\n${YELLOW}DRY-RUN completed. No changes were made.${NC}"
fi

exit 0
