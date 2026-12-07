# Fedora Pop!_OS Remix - Enterprise Security Hardening Guide

## Table of Contents
1. [Quick Start](#quick-start)
2. [Kernel Hardening](#kernel-hardening)
3. [AppArmor Security Profiles](#apparmor-security-profiles)
4. [Audit & Logging](#audit--logging)
5. [Firewall Configuration](#firewall-configuration)
6. [SSH Hardening](#ssh-hardening)
7. [File System Security](#file-system-security)
8. [Compliance & Verification](#compliance--verification)
9. [Troubleshooting](#troubleshooting)

---

## Quick Start

### Prerequisites
- Root/sudo access
- Fedora-based system
- AppArmor and auditd packages
- Firewalld service

### One-Step Hardening

```bash
# Apply all security hardening
sudo scripts/kernel-hardening.sh

# After reboot, verify hardening
sudo scripts/security-verify.sh
```

### Detailed Steps

1. **Apply Kernel Hardening:**
   ```bash
   sudo bash scripts/kernel-hardening.sh
   ```

2. **Regenerate GRUB Configuration:**
   ```bash
   sudo grub2-mkconfig -o /boot/grub2/grub.cfg
   ```

3. **Reboot System:**
   ```bash
   sudo systemctl reboot
   ```

4. **Verify Hardening After Reboot:**
   ```bash
   sudo bash scripts/security-verify.sh
   ```

5. **Enable and Start Services:**
   ```bash
   sudo systemctl enable --now apparmor
   sudo systemctl enable --now auditd
   sudo systemctl enable --now firewalld
   ```

---

## Kernel Hardening

### Overview
Kernel hardening applies security-critical boot parameters and sysctl configurations to protect against known kernel vulnerabilities (Spectre, Meltdown) and privilege escalation attacks.

### Kernel Boot Parameters

| Parameter | Purpose | Protection |
|-----------|---------|-----------|
| `slab_nomerge` | Prevents heap slab merging | Heap exploitation (Use-After-Free) |
| `pti=on` / `kpti=on` | Page Table Isolation | Meltdown (CVE-2017-5754) |
| `slub_debug=FZ` | Heap hardening | Memory corruption |
| `iommu=force` | Force I/O MMU | DMA attacks, Thunderbolt/FireWire |
| `iommu.strict=1` | Strict IOMMU mode | Enhanced I/O isolation |
| `init_on_alloc=1` | Clear heap allocations | Information disclosure |
| `init_on_free=1` | Clear freed memory | Use-after-free exploitation |
| `page_alloc.shuffle=1` | Randomize page allocation | Heap exploitation |
| `randomize_kstack_offset=1` | Kernel stack randomization | ROP/JOP attacks |
| `mitigations=auto,nosmt` | CPU mitigations, disable SMT | Spectre/MeltdownVariants |
| `apparmor=1` | Enable AppArmor | Mandatory access control |

### Sysctl Hardening Parameters

#### CPU Protection
```bash
kernel.kptr_restrict = 2              # Hide kernel pointers
kernel.dmesg_restrict = 1             # Restrict kernel message access
kernel.unprivileged_bpf_disabled = 1  # Disable unprivileged BPF
kernel.unprivileged_userns_clone = 0  # Restrict namespace creation
```

#### Memory Protection
```bash
vm.mmap_min_addr = 65536              # Prevent NULL pointer dereference
kernel.yama.ptrace_scope = 2          # Restrict process tracing
kernel.kexec_load_disabled = 1        # Disable kernel execution
```

#### File System Protection
```bash
fs.protected_symlinks = 1             # Protect against symlink races
fs.protected_hardlinks = 1            # Restrict hardlink creation
fs.protected_fifos = 2                # Restrict FIFO access
fs.protected_regular = 2              # Restrict file access
```

#### Network Hardening
```bash
net.ipv4.tcp_syncookies = 1           # SYN flood protection
net.ipv4.conf.all.send_redirects = 0  # Disable ICMP redirects
net.ipv4.conf.all.accept_source_route = 0  # Disable source routing
net.ipv6.conf.all.accept_redirects = 0    # Disable IPv6 redirects
```

#### ASLR
```bash
kernel.randomize_va_space = 2         # Full ASLR for all processes
```

### Module Hardening

Dangerous kernel modules are blacklisted:
- **bluetooth** - Unnecessary attack vector
- **firewire** - DMA attack vector
- **thunderbolt** - DMA attack vector
- **dccp** - Rarely used, potential DoS
- **sctp** - Rarely used
- **rds** - Rarely used
- **tipc** - Rarely used
- **can** - CAN bus (automotive)

---

## AppArmor Security Profiles

### Overview
AppArmor provides mandatory access control (MAC) through per-application security profiles. Profiles restrict what system resources each application can access.

### Available Profiles

#### 1. SSHD Profile (`/etc/apparmor/profiles.d/sshd`)

**Restrictions:**
- File access: SSH config, host keys, user home directories
- Network: TCP/IPv6 socket access
- Capabilities: Only required for SSH operation
- Denies: Access to /etc/shadow, /root, /proc/mem

**Verification:**
```bash
sudo aa-status | grep sshd
sudo aa-logprof  # Review any DENY events
```

#### 2. NetworkManager Profile (`/etc/apparmor/profiles.d/NetworkManager`)

**Restrictions:**
- Network interfaces and configuration
- DNS and DHCP operations
- System services (dnsmasq, dhclient)
- D-Bus communication
- Denies: Direct access to sensitive files

**Verification:**
```bash
sudo systemctl restart NetworkManager
sudo tail -f /var/log/audit/audit.log | grep NetworkManager
```

#### 3. Podman Profile (`/etc/apparmor/profiles.d/podman`)

**Restrictions:**
- Container storage and runtime
- Mount operations and namespaces
- Cgroup access
- Network and IPC namespaces

**Verification:**
```bash
podman run --rm alpine echo "Hello from container"
sudo aa-status | grep podman
```

#### 4. Docker Profile (`/etc/apparmor/profiles.d/docker`)

**Restrictions:**
- Docker storage and runtime
- Mount and pivot_root operations
- Container networking
- Similar to Podman profile

---

## Audit & Logging

### Overview
Auditd provides comprehensive system auditing for compliance and security monitoring. Audit rules log:
- File access and modifications
- Privilege escalation (sudo, su)
- System configuration changes
- Sensitive file access
- Process execution

### Key Audit Rules

#### Privilege Escalation
```bash
# Sudo execution
-a exit,always -F path=/usr/bin/sudo -F auid>=1000 -k sudo_exec

# Su command
-a exit,always -F path=/usr/bin/su -F auid>=1000 -k su_exec

# Setuid/setgid changes
-a exit,always -F arch=b64 -S chmod,fchmod -F auid>=1000 -k setuid_changes
```

#### File Access
```bash
# /etc directory changes
-w /etc/ -p wa -k etc_modifications

# Sensitive files
-w /etc/passwd -p wa -k passwd_changes
-w /etc/shadow -p wa -k shadow_changes
-w /etc/sudoers -p wa -k sudoers_changes
```

#### System Calls
```bash
# Process execution
-a exit,always -F arch=b64 -S execve -k exec

# File opens
-a exit,always -F arch=b64 -S open,openat -F auid>=1000 -k file_access
```

### Loading and Managing Rules

**Load audit rules:**
```bash
sudo augenrules --load
sudo systemctl restart auditd
```

**View current rules:**
```bash
sudo auditctl -l
```

**Check audit status:**
```bash
sudo systemctl status auditd
sudo ausearch -k exec | tail -20  # Last 20 executions
```

### Log Analysis

**Search for specific events:**
```bash
# Privilege escalation attempts
sudo ausearch -k sudo_exec

# File modifications
sudo ausearch -k etc_modifications

# Failed access attempts
sudo ausearch -k access_denied
```

**Generate audit report:**
```bash
sudo aureport --auth  # Authentication summary
sudo aureport --file  # File access summary
sudo aureport --syscall  # System call summary
```

### Log Rotation

Audit logs are rotated via `/etc/audit/rules.d/hardening.rules`. Configure in `/etc/logrotate.d/auditd`:

```bash
/var/log/audit/audit.log {
    rotate 30           # Keep 30 days
    daily              # Rotate daily
    compress           # Compress old logs
    delaycompress      # Don't compress current log
    notifempty         # Don't rotate empty logs
    postrotate         # Notify auditd
        systemctl kill -s HUP auditd
    endscript
}
```

---

## Firewall Configuration

### Overview
Firewalld provides stateful firewall protection with zone-based configuration. Default setup:
- **Public Zone**: Minimal access (SSH only by default)
- **Trusted Zone**: Allow all traffic (configure for specific networks)
- **Default Behavior**: Drop inbound, allow outbound

### Public Zone Configuration

**Allowed inbound:**
- SSH (tcp/22)
- DHCP (udp/68)
- Ping (ICMP, rate-limited)

**Blocked inbound:**
- All other traffic (dropped)

**Protection against:**
- SYN floods
- Port scans (SYN+FIN, NULL, Xmas)
- DHCP floods

### Enabling Firewall

```bash
# Enable and start firewalld
sudo systemctl enable firewalld
sudo systemctl start firewalld

# Check status
sudo firewall-cmd --list-all --zone=public

# Add a service
sudo firewall-cmd --zone=public --add-service=http --permanent
sudo firewall-cmd --reload
```

### Common Firewall Operations

**Allow SSH from specific network:**
```bash
sudo firewall-cmd --zone=public --add-source=192.168.1.0/24 --permanent
sudo firewall-cmd --reload
```

**Allow HTTP/HTTPS:**
```bash
sudo firewall-cmd --zone=public --add-service=http --permanent
sudo firewall-cmd --zone=public --add-service=https --permanent
sudo firewall-cmd --reload
```

**Add custom port:**
```bash
sudo firewall-cmd --zone=public --add-port=8080/tcp --permanent
sudo firewall-cmd --reload
```

**View firewall rules:**
```bash
sudo firewall-cmd --list-all --zone=public
```

---

## SSH Hardening

### Recommended SSH Configuration

**Location:** `/etc/ssh/sshd_config`

```bash
# Root login
PermitRootLogin no

# Public key authentication (required)
PubkeyAuthentication yes
AuthorizedKeysFile .ssh/authorized_keys

# Disable password authentication
PasswordAuthentication no

# Disable X11 forwarding
X11Forwarding no

# Restrict login attempts
MaxAuthTries 3
MaxSessions 10

# Protocol version
Protocol 2

# Cipher hardening
Ciphers chacha20-poly1305@openssh.com,aes256-gcm@openssh.com,aes256-ctr
MACs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com
KexAlgorithms curve25519-sha256,diffie-hellman-group16-sha512

# Timeouts
ClientAliveInterval 300
ClientAliveCountMax 2

# Security options
StrictModes yes
IgnoreRhosts yes
HostbasedAuthentication no
GSSAPIAuthentication no
KerberosAuthentication no
UsePAM yes

# Logging
SyslogFacility AUTH
LogLevel VERBOSE
```

### SSH Key Generation

**Generate ed25519 key (recommended):**
```bash
ssh-keygen -t ed25519 -C "user@hostname"
chmod 600 ~/.ssh/id_ed25519
chmod 644 ~/.ssh/id_ed25519.pub
```

**Add to server:**
```bash
# On client
ssh-copy-id -i ~/.ssh/id_ed25519.pub user@server

# Or manually
cat ~/.ssh/id_ed25519.pub | ssh user@server 'mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys'
ssh user@server 'chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys'
```

---

## File System Security

### File Permissions

**Sensitive files should have restricted permissions:**

```bash
# Ownership and permissions
-rw-r--r-- root:root /etc/passwd      (644)
-rw------- root:root /etc/shadow      (640)
-rw-r--r-- root:root /etc/group       (644)
-rw------- root:root /etc/gshadow     (640)
-r--r----- root:root /etc/sudoers     (440)
drwx------ root:root /root            (700)
```

**Fix permissions:**
```bash
sudo chmod 644 /etc/passwd
sudo chmod 640 /etc/shadow
sudo chmod 644 /etc/group
sudo chmod 640 /etc/gshadow
sudo chmod 440 /etc/sudoers
sudo chmod 700 /root
```

### File Integrity Monitoring

**Install aide (Advanced Intrusion Detection Environment):**
```bash
sudo dnf install aide
sudo aide --init
sudo mv /var/lib/aide/aide.db.new /var/lib/aide/aide.db
```

**Check file integrity:**
```bash
sudo aide --check
```

**Schedule daily checks:**
```bash
# Create cron job
echo "0 2 * * * root /usr/bin/aide --check > /var/log/aide-check.log 2>&1" | \
    sudo tee /etc/cron.d/aide-daily
```

---

## Compliance & Verification

### Running Security Verification

```bash
# Run comprehensive security check
sudo bash scripts/security-verify.sh
```

### CIS Fedora Benchmark

The hardening applies many CIS Fedora Linux Benchmark recommendations:

- 1.1.x Filesystem Configuration (tmpfs, /var, /home)
- 2.x Configure Filesystem
- 3.x Configure Network Parameters
- 4.1.x Configure Audit
- 5.1.x Configure SSH
- 5.2.x Configure sudo
- 5.3.x Restrict access to su command

**Reference:** https://www.cisecurity.org/benchmark/fedora

### NIST Guidelines

Hardening aligns with NIST Cybersecurity Framework:

- **Identify**: Asset inventory (audit logs)
- **Protect**: Access controls (AppArmor, firewall)
- **Detect**: Logging and monitoring (auditd)
- **Respond**: Log analysis and incident response
- **Recover**: Backup and system restore

---

## Troubleshooting

### Kernel Parameters Not Applied

**Problem:** Kernel parameters show in cmdline but sysctl values incorrect

**Solution:**
```bash
# Apply sysctl parameters manually
sudo sysctl -p /etc/sysctl.d/99-kernel-hardening.conf

# Check applied values
sysctl kernel.kptr_restrict
```

### AppArmor Denials

**Check denial logs:**
```bash
sudo tail -f /var/log/audit/audit.log | grep APPARMOR
```

**Switch profile to complain mode for debugging:**
```bash
sudo aa-complain /usr/sbin/sshd
```

**Generate rules from denials:**
```bash
sudo aa-logprof
```

**Switch back to enforce mode:**
```bash
sudo aa-enforce /usr/sbin/sshd
```

### Audit Rules Not Loaded

**Problem:** `auditctl -l` shows no rules

**Solution:**
```bash
# Load rules
sudo augenrules --load
sudo systemctl restart auditd

# Verify
sudo auditctl -l | head -10
```

### SSH Connection Refused

**Check SSH service:**
```bash
sudo systemctl status sshd
sudo systemctl restart sshd
```

**Check AppArmor profile:**
```bash
sudo aa-status | grep sshd
sudo tail -f /var/log/audit/audit.log | grep sshd
```

**Check firewall:**
```bash
sudo firewall-cmd --zone=public --list-ports
# Should show 22/tcp
```

### Firewall Blocking Traffic

**Check zone configuration:**
```bash
sudo firewall-cmd --list-all --zone=public
```

**Add service temporarily (testing only):**
```bash
sudo firewall-cmd --zone=public --add-service=http
# View without --permanent to test
```

**Permanently add service:**
```bash
sudo firewall-cmd --zone=public --add-service=http --permanent
sudo firewall-cmd --reload
```

### High Audit Log Volume

**Problem:** Audit logs growing too large

**Solution:**
1. Remove non-critical rules
2. Add rate limiting
3. Configure log rotation in `/etc/logrotate.d/auditd`
4. Use key filtering

```bash
# Example: Filter only specific audit keys
sudo auditctl -D  # Clear rules
sudo auditctl -a exit,always -F arch=b64 -S execve -k exec  # Specific rule
sudo systemctl restart auditd
```

---

## Additional Resources

- **AppArmor:** https://gitlab.com/apparmor/apparmor/wikis/home
- **Auditd:** https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/configuring_auditing/
- **Firewalld:** https://firewalld.org/documentation/
- **CIS Benchmarks:** https://www.cisecurity.org/benchmarks/
- **NIST Framework:** https://www.nist.gov/cyberframework/

---

**Last Updated:** 2026-12-06  
**Version:** 1.0  
**Maintainer:** Fedora Pop!_OS Remix Security Team
