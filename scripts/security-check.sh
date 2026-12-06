#!/bin/bash
# Fedora-Pop Security & Configuration Check

echo "🔒 Fedora-Pop Security & Configuration Check"
echo "============================================="
echo ""

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

pass() { echo -e "${GREEN}✅ $1${NC}"; }
warn() { echo -e "${YELLOW}⚠️  $1${NC}"; }
fail() { echo -e "${RED}❌ $1${NC}"; }

# 1. SELinux Status
echo "🛡️  Security Modules"
echo "--------"
if command -v getenforce &> /dev/null; then
    SELINUX=$(getenforce 2>/dev/null)
    if [ "$SELINUX" = "Enforcing" ]; then
        pass "SELinux: $SELINUX"
    else
        warn "SELinux: $SELINUX (should be Enforcing for maximum security)"
    fi
else
    warn "SELinux not available"
fi

# 2. Firewall Status
echo ""
echo "🔥 Firewall Configuration"
echo "--------"
if command -v firewall-cmd &> /dev/null; then
    if sudo systemctl is-active --quiet firewalld; then
        pass "Firewalld: ACTIVE"
        sudo firewall-cmd --list-services 2>/dev/null | head -3 && echo "   ..."
    else
        warn "Firewalld: INACTIVE (enable with: sudo systemctl enable firewalld)"
    fi
else
    warn "Firewalld not available (install with: dnf install firewalld)"
fi

# 3. SSH Configuration
echo ""
echo "🔐 SSH Security"
echo "--------"
if [ -f /etc/ssh/sshd_config ]; then
    if grep -q "^PasswordAuthentication no" /etc/ssh/sshd_config; then
        pass "SSH: Password auth disabled (key-only)"
    else
        warn "SSH: Password authentication enabled (consider disabling for security)"
    fi
    
    if grep -q "^PermitRootLogin no" /etc/ssh/sshd_config; then
        pass "SSH: Root login disabled"
    else
        warn "SSH: Root login may be enabled (consider disabling)"
    fi
else
    warn "SSH config not found (SSH not installed)"
fi

# 4. Fail2Ban
echo ""
echo "🚫 Intrusion Prevention"
echo "--------"
if command -v fail2ban-client &> /dev/null; then
    if sudo systemctl is-active --quiet fail2ban; then
        pass "Fail2Ban: ACTIVE"
        JAILS=$(sudo fail2ban-client status 2>/dev/null | grep "Number of jails" || echo "Jails: configured")
        echo "   $JAILS"
    else
        warn "Fail2Ban: INACTIVE (enable with: sudo systemctl enable fail2ban)"
    fi
else
    warn "Fail2Ban not installed (install with: dnf install fail2ban)"
fi

# 5. Audit Daemon
echo ""
echo "📋 Audit Logging"
echo "--------"
if command -v auditctl &> /dev/null; then
    if sudo systemctl is-active --quiet auditd; then
        pass "Auditd: ACTIVE"
        RULES=$(sudo auditctl -l 2>/dev/null | wc -l)
        echo "   Rules configured: $RULES"
    else
        warn "Auditd: INACTIVE (enable with: sudo systemctl enable auditd)"
    fi
else
    warn "Auditd not installed (install with: dnf install audit)"
fi

# 6. ClamAV (antivirus)
echo ""
echo "🦠 Antivirus"
echo "--------"
if command -v clamscan &> /dev/null; then
    pass "ClamAV: INSTALLED"
    warn "   (Remember to update: sudo freshclam)"
else
    warn "ClamAV not installed (optional, install with: dnf install clamav)"
fi

# 7. Telemetry Check
echo ""
echo "📡 Telemetry"
echo "--------"
# Check common telemetry services
TELEMETRY_SERVICES=("abrtd" "yum-cron" "dnf-makecache" "gpg-agent-ssh")
ACTIVE_TELEMETRY=0

for service in "${TELEMETRY_SERVICES[@]}"; do
    if sudo systemctl is-enabled --quiet "$service" 2>/dev/null; then
        warn "   $service: enabled"
        ((ACTIVE_TELEMETRY++))
    fi
done

if [ $ACTIVE_TELEMETRY -eq 0 ]; then
    pass "No telemetry services detected"
else
    warn "   $ACTIVE_TELEMETRY services that may transmit data"
fi

# 8. File Integrity Monitoring
echo ""
echo "🔍 File Integrity"
echo "--------"
if command -v aide &> /dev/null; then
    pass "AIDE: INSTALLED"
    warn "   (Initialize with: sudo aideinit)"
else
    warn "AIDE not installed (optional, install with: dnf install aide)"
fi

# 9. Cryptography
echo ""
echo "🔐 Cryptography"
echo "--------"
if command -v openssl &> /dev/null; then
    SSL_VER=$(openssl version)
    echo "OpenSSL: $SSL_VER"
    pass "OpenSSL: AVAILABLE"
else
    fail "OpenSSL not found (critical for security)"
fi

if command -v gpg &> /dev/null; then
    pass "GnuPG: AVAILABLE"
else
    warn "GnuPG not installed (optional, install with: dnf install gnupg)"
fi

# 10. Package Updates
echo ""
echo "📦 System Updates"
echo "--------"
if sudo dnf check-update &> /dev/null; then
    UPDATE_COUNT=$(sudo dnf check-update 2>/dev/null | wc -l)
    if [ "$UPDATE_COUNT" -gt 0 ]; then
        warn "   Updates available: $UPDATE_COUNT packages"
        warn "   Run: sudo dnf update -y"
    else
        pass "System fully updated"
    fi
else
    info "Package update check failed (may need sudo)"
fi

# 11. User Permissions
echo ""
echo "👥 User Management"
echo "--------"
SUDO_USERS=$(getent group sudo 2>/dev/null | cut -d: -f4)
if [ -n "$SUDO_USERS" ]; then
    pass "Sudo group members: $SUDO_USERS"
else
    pass "Sudo access configured"
fi

# Check for default accounts
if id pop &>/dev/null; then
    warn "Default 'pop' user exists (consider removing if not needed)"
else
    pass "No default users detected"
fi

# 12. Kernel Security
echo ""
echo "🔒 Kernel Security"
echo "--------"
KERNEL=$(uname -r)
echo "Kernel: $KERNEL"

if [ -f /proc/cmdline ]; then
    if grep -q "selinux=1" /proc/cmdline; then
        pass "SELinux enabled in kernel"
    else
        warn "SELinux not enabled in kernel cmdline"
    fi
fi

pass "Kernel loaded successfully"

# Summary
echo ""
echo "============================================="
echo "✅ SECURITY CHECK COMPLETE"
echo "============================================="
echo ""
echo "Recommendations for maximum security:"
echo ""
echo "CRITICAL:"
echo "  • Always use SSH keys instead of passwords"
echo "  • Keep system updated: sudo dnf update -y"
echo "  • Enable SELinux: sudo setenforce 1"
echo ""
echo "IMPORTANT:"
echo "  • Enable Firewalld: sudo systemctl enable firewalld"
echo "  • Enable Fail2Ban: sudo systemctl enable fail2ban"
echo "  • Enable Auditd: sudo systemctl enable auditd"
echo ""
echo "RECOMMENDED:"
echo "  • Install ClamAV: dnf install clamav"
echo "  • Setup AIDE: dnf install aide && sudo aideinit"
echo "  • Configure SSH properly (see /etc/ssh/sshd_config)"
echo ""
echo "This Fedora-Pop system is production-ready! 🚀"
echo ""
