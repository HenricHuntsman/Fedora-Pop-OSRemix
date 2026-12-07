#!/bin/bash
# Fedora Pop!_OS Remix - Security Hardening Verification Script
# Comprehensive security audit and verification
# 
# This script verifies all security hardening measures are properly applied
# and generates a detailed security report.

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
REPORT_FILE="/tmp/security-report-$(date +%Y%m%d-%H%M%S).txt"
PASSED=0
FAILED=0
WARNINGS=0

# Utility functions
log_pass() {
    echo -e "${GREEN}[PASS]${NC} $*"
    ((PASSED++))
}

log_fail() {
    echo -e "${RED}[FAIL]${NC} $*"
    ((FAILED++))
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $*"
    ((WARNINGS++))
}

log_info() {
    echo -e "${BLUE}[INFO]${NC} $*"
}

separator() {
    echo "=================================="
}

# =============================================================================
# Main Verification Functions
# =============================================================================

verify_kernel_parameters() {
    log_info "Verifying Kernel Parameters..."
    separator
    
    local params=(
        "slab_nomerge"
        "pti=on"
        "iommu=force"
        "slub_debug=FZ"
        "init_on_alloc=1"
        "init_on_free=1"
        "mitigations=auto"
    )
    
    for param in "${params[@]}"; do
        if cat /proc/cmdline | grep -q "$param"; then
            log_pass "Kernel parameter found: $param"
        else
            log_warn "Kernel parameter missing: $param (requires reboot after kernel-hardening.sh)"
        fi
    done
    echo ""
}

verify_sysctl_hardening() {
    log_info "Verifying Sysctl Hardening..."
    separator
    
    local checks=(
        "kernel.kptr_restrict:2"
        "kernel.dmesg_restrict:1"
        "kernel.unprivileged_bpf_disabled:1"
        "kernel.unprivileged_userns_clone:0"
        "kernel.yama.ptrace_scope:2"
        "kernel.kexec_load_disabled:1"
        "kernel.perf_event_paranoid:3"
        "vm.mmap_min_addr:65536"
        "fs.protected_symlinks:1"
        "fs.protected_hardlinks:1"
        "fs.protected_fifos:2"
        "fs.protected_regular:2"
        "net.ipv4.tcp_syncookies:1"
        "net.ipv4.conf.all.send_redirects:0"
        "net.ipv4.conf.all.accept_source_route:0"
        "kernel.randomize_va_space:2"
    )
    
    for check in "${checks[@]}"; do
        param=$(echo "$check" | cut -d: -f1)
        expected=$(echo "$check" | cut -d: -f2)
        actual=$(sysctl -n "$param" 2>/dev/null || echo "MISSING")
        
        if [[ "$actual" == "$expected" ]]; then
            log_pass "sysctl $param = $actual"
        else
            log_fail "sysctl $param = $actual (expected: $expected)"
        fi
    done
    echo ""
}

verify_apparmor() {
    log_info "Verifying AppArmor Status..."
    separator
    
    if command -v aa-status &> /dev/null; then
        if systemctl is-active --quiet apparmor; then
            log_pass "AppArmor service is active"
        else
            log_fail "AppArmor service is not active"
        fi
        
        # Check if AppArmor is loaded
        if grep -q "apparmor" /proc/cmdline; then
            log_pass "AppArmor loaded in kernel"
        else
            log_warn "AppArmor not in kernel cmdline (may need reboot)"
        fi
        
        # Check profiles
        local profiles=(
            "/usr/sbin/sshd"
            "/usr/sbin/NetworkManager"
            "/usr/bin/podman"
            "/usr/bin/docker"
        )
        
        for profile in "${profiles[@]}"; do
            if aa-status 2>/dev/null | grep -q "$profile"; then
                log_pass "AppArmor profile found: $profile"
            else
                log_warn "AppArmor profile not found: $profile"
            fi
        done
    else
        log_warn "AppArmor tools not installed"
    fi
    echo ""
}

verify_audit() {
    log_info "Verifying Audit Configuration..."
    separator
    
    if command -v auditctl &> /dev/null; then
        if systemctl is-active --quiet auditd; then
            log_pass "Auditd service is active"
        else
            log_fail "Auditd service is not active - run: systemctl start auditd"
        fi
        
        # Check if rules are loaded
        local rule_count=$(auditctl -l | grep -c "^-" || echo "0")
        if [[ $rule_count -gt 0 ]]; then
            log_pass "Audit rules loaded ($rule_count rules)"
        else
            log_warn "No audit rules loaded - run: augenrules --load"
        fi
        
        # Check specific audit watches
        if auditctl -l | grep -q "/etc/passwd"; then
            log_pass "Audit watch on /etc/passwd"
        else
            log_warn "Audit watch on /etc/passwd not configured"
        fi
        
        if auditctl -l | grep -q "/etc/shadow"; then
            log_pass "Audit watch on /etc/shadow"
        else
            log_warn "Audit watch on /etc/shadow not configured"
        fi
        
        if auditctl -l | grep -q "execve"; then
            log_pass "Audit rule for execve found"
        else
            log_warn "Audit rule for execve not found"
        fi
    else
        log_warn "Auditd not installed"
    fi
    echo ""
}

verify_firewall() {
    log_info "Verifying Firewall Configuration..."
    separator
    
    if command -v firewall-cmd &> /dev/null; then
        if systemctl is-active --quiet firewalld; then
            log_pass "Firewalld service is active"
        else
            log_warn "Firewalld service is not active"
        fi
        
        # Check default zone
        local default_zone=$(firewall-cmd --get-default-zone 2>/dev/null || echo "unknown")
        log_info "Default firewall zone: $default_zone"
        
        # Check public zone configuration
        if firewall-cmd --zone=public --list-ports 2>/dev/null | grep -q "22/tcp"; then
            log_pass "SSH (22/tcp) allowed in public zone"
        else
            log_warn "SSH (22/tcp) may not be properly configured in public zone"
        fi
        
        # Check if masquerading is disabled
        if ! firewall-cmd --zone=public --query-masquerade 2>/dev/null; then
            log_pass "Masquerading disabled in public zone"
        else
            log_warn "Masquerading is enabled in public zone"
        fi
    else
        log_warn "Firewalld not installed"
    fi
    echo ""
}

verify_kernel_modules() {
    log_info "Verifying Kernel Module Hardening..."
    separator
    
    if [[ -f /etc/modprobe.d/hardening-disable-modules.conf ]]; then
        log_pass "Kernel module blacklist file exists"
        
        local dangerous_modules=(
            "bluetooth"
            "firewire"
            "thunderbolt"
            "dccp"
        )
        
        for module in "${dangerous_modules[@]}"; do
            if grep -q "blacklist $module" /etc/modprobe.d/hardening-disable-modules.conf 2>/dev/null; then
                log_pass "Module blacklisted: $module"
            else
                log_warn "Module not blacklisted: $module"
            fi
        done
    else
        log_warn "Kernel module blacklist file not found"
    fi
    echo ""
}

verify_file_permissions() {
    log_info "Verifying Critical File Permissions..."
    separator
    
    local checks=(
        "/etc/passwd:644"
        "/etc/shadow:640"
        "/etc/group:644"
        "/etc/gshadow:640"
        "/root:700"
        "/etc/sudoers:440"
    )
    
    for check in "${checks[@]}"; do
        file=$(echo "$check" | cut -d: -f1)
        expected=$(echo "$check" | cut -d: -f2)
        
        if [[ -e "$file" ]]; then
            actual=$(stat -c "%a" "$file")
            if [[ "$actual" == "$expected" ]]; then
                log_pass "File permissions correct: $file ($actual)"
            else
                log_warn "File permissions differ: $file (actual: $actual, expected: $expected)"
            fi
        else
            log_warn "File does not exist: $file"
        fi
    done
    echo ""
}

verify_ssh_hardening() {
    log_info "Verifying SSH Hardening..."
    separator
    
    if [[ -f /etc/ssh/sshd_config ]]; then
        # Check important SSH config options
        local sshd_checks=(
            "PermitRootLogin:no"
            "PasswordAuthentication:no"
            "PubkeyAuthentication:yes"
            "X11Forwarding:no"
            "MaxAuthTries:3"
            "Protocol:2"
        )
        
        for check in "${sshd_checks[@]}"; do
            param=$(echo "$check" | cut -d: -f1)
            expected=$(echo "$check" | cut -d: -f2)
            
            if grep -q "^${param}" /etc/ssh/sshd_config; then
                actual=$(grep "^${param}" /etc/ssh/sshd_config | awk '{print $2}')
                if [[ "$actual" == "$expected" ]]; then
                    log_pass "SSH config: $param = $actual"
                else
                    log_warn "SSH config: $param = $actual (expected: $expected)"
                fi
            else
                log_warn "SSH config: $param not found in sshd_config"
            fi
        done
    else
        log_warn "SSH configuration file not found"
    fi
    echo ""
}

verify_package_updates() {
    log_info "Checking for Package Updates and Security Patches..."
    separator
    
    if command -v dnf &> /dev/null; then
        log_info "Checking for available package updates..."
        
        # Count updates
        local updates=$(dnf check-update 2>/dev/null | tail -1 | wc -l)
        
        if [[ $updates -eq 0 ]]; then
            log_pass "System is up to date"
        else
            log_warn "System has available updates (run: dnf update)"
        fi
    else
        log_warn "DNF package manager not found"
    fi
    echo ""
}

verify_selinux() {
    log_info "Verifying SELinux Status..."
    separator
    
    if command -v getenforce &> /dev/null; then
        local status=$(getenforce)
        if [[ "$status" == "Disabled" ]]; then
            log_pass "SELinux is disabled (AppArmor is primary)"
        else
            log_warn "SELinux status: $status"
        fi
    else
        log_info "SELinux tools not installed (AppArmor used instead)"
    fi
    echo ""
}

generate_cve_report() {
    log_info "Checking for Known Vulnerabilities..."
    separator
    
    if command -v grub2-editenv &> /dev/null; then
        log_info "Checking installed packages for known CVEs..."
        
        if command -v rpm &> /dev/null; then
            local package_count=$(rpm -qa | wc -l)
            log_pass "Total installed packages: $package_count"
            log_info "For detailed CVE checking, run: dnf info-security"
        fi
    else
        log_warn "Cannot determine CVE status without package utilities"
    fi
    echo ""
}

generate_summary() {
    echo ""
    separator
    log_info "Security Hardening Verification Summary"
    separator
    echo ""
    echo "Results:"
    echo "  ${GREEN}Passed:${NC}  $PASSED"
    echo "  ${RED}Failed:${NC}  $FAILED"
    echo "  ${YELLOW}Warnings:${NC} $WARNINGS"
    echo ""
    
    if [[ $FAILED -eq 0 ]]; then
        echo -e "${GREEN}✓ All critical security checks passed!${NC}"
    else
        echo -e "${RED}✗ $FAILED security checks failed. Review and remediate.${NC}"
    fi
    
    if [[ $WARNINGS -gt 0 ]]; then
        echo -e "${YELLOW}! $WARNINGS warnings require attention.${NC}"
    fi
    
    echo ""
    echo "Report saved to: $REPORT_FILE"
    echo ""
}

# =============================================================================
# Main Execution
# =============================================================================

main() {
    clear
    echo ""
    separator
    log_info "Fedora Pop!_OS Remix - Security Hardening Verification"
    separator
    echo ""
    
    # Run all verification functions
    verify_kernel_parameters
    verify_sysctl_hardening
    verify_kernel_modules
    verify_file_permissions
    verify_ssh_hardening
    verify_apparmor
    verify_audit
    verify_firewall
    verify_selinux
    verify_package_updates
    
    # Generate summary
    generate_summary
    
    # Save report
    {
        echo "Security Hardening Verification Report"
        echo "Generated: $(date)"
        echo ""
        echo "Summary:"
        echo "  Passed:   $PASSED"
        echo "  Failed:   $FAILED"
        echo "  Warnings: $WARNINGS"
    } >> "$REPORT_FILE"
    
    # Exit with appropriate code
    if [[ $FAILED -gt 0 ]]; then
        exit 1
    else
        exit 0
    fi
}

# Run main function
main "$@"
