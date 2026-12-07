#!/bin/bash
#
# Fedora Pop!_OSRemix Monitoring Suite Installation
# Complete setup for system monitoring, profiling, and performance dashboards
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_banner() {
    echo -e "${BLUE}"
    cat << "EOF"
╔═════════════════════════════════════════════════════════════╗
║                                                             ║
║   Fedora Pop!_OSRemix Monitoring Suite Installation       ║
║   Performance Dashboard • Profiling • Gaming Monitor       ║
║                                                             ║
╚═════════════════════════════════════════════════════════════╝
EOF
    echo -e "${NC}"
}

check_requirements() {
    log_info "Checking system requirements..."
    
    local missing=()
    
    # Check Python
    if ! command -v python3 &> /dev/null; then
        missing+=("python3")
    fi
    
    # Check psutil module
    if ! python3 -c "import psutil" 2>/dev/null; then
        missing+=("python3-psutil")
    fi
    
    # Check required system tools
    for tool in sudo dmidecode; do
        if ! command -v "$tool" &> /dev/null; then
            missing+=("$tool")
        fi
    done
    
    if [ ${#missing[@]} -gt 0 ]; then
        log_warning "Missing dependencies: ${missing[*]}"
        log_info "Installing dependencies..."
        
        sudo dnf install -y \
            python3-psutil \
            python3-flask \
            python3-flask-cors \
            sysstat \
            dmidecode \
            linux-tools \
            perf \
            2>&1 | grep -v "^Failed" || true
    fi
    
    log_success "Requirements check complete"
}

install_system_monitor() {
    log_info "Installing System Monitor App..."
    
    local source="/workspaces/Fedora-Pop-OSRemix/overlay/usr/bin/fedora-pop-monitor"
    local target="/usr/local/bin/fedora-pop-monitor"
    
    if [ -f "$source" ]; then
        sudo cp "$source" "$target"
        sudo chmod +x "$target"
        log_success "System Monitor installed: $target"
    else
        log_error "Source file not found: $source"
        return 1
    fi
}

install_game_monitor() {
    log_info "Installing Gaming Performance Monitor..."
    
    local source="/workspaces/Fedora-Pop-OSRemix/overlay/usr/bin/game-monitor"
    local target="/usr/local/bin/game-monitor"
    
    if [ -f "$source" ]; then
        sudo cp "$source" "$target"
        sudo chmod +x "$target"
        log_success "Game Monitor installed: $target"
    else
        log_error "Source file not found: $source"
        return 1
    fi
}

install_profiling_suite() {
    log_info "Installing Performance Profiling Suite..."
    
    local source="/workspaces/Fedora-Pop-OSRemix/scripts/profile-system.sh"
    local target="/usr/local/bin/profile-system"
    
    if [ -f "$source" ]; then
        sudo cp "$source" "$target"
        sudo chmod +x "$target"
        log_success "Profiling Suite installed: $target"
    else
        log_error "Source file not found: $source"
        return 1
    fi
}

install_development_profiling() {
    log_info "Installing Development Profiling Setup..."
    
    local source="/workspaces/Fedora-Pop-OSRemix/scripts/setup-profiling.sh"
    local target="/usr/local/bin/setup-profiling"
    
    if [ -f "$source" ]; then
        sudo cp "$source" "$target"
        sudo chmod +x "$target"
        
        # Run setup
        "$target"
        
        log_success "Development profiling setup complete"
    else
        log_error "Source file not found: $source"
        return 1
    fi
}

install_web_dashboard() {
    log_info "Installing Web Dashboard..."
    
    local source="/workspaces/Fedora-Pop-OSRemix/scripts/web-dashboard.sh"
    local target="/usr/local/bin/fedora-pop-dashboard"
    
    if [ -f "$source" ]; then
        sudo cp "$source" "$target"
        sudo chmod +x "$target"
        log_success "Web Dashboard installed: $target"
    else
        log_error "Source file not found: $source"
        return 1
    fi
}

install_configurations() {
    log_info "Installing system configurations..."
    
    # Journald configuration
    if [ -f "/workspaces/Fedora-Pop-OSRemix/overlay/etc/journald.d/fedora-pop-performance.conf" ]; then
        sudo mkdir -p /etc/journald.d
        sudo cp /workspaces/Fedora-Pop-OSRemix/overlay/etc/journald.d/fedora-pop-performance.conf \
            /etc/journald.d/
        log_success "Journald configuration installed"
    fi
    
    # Rsyslog configuration
    if [ -f "/workspaces/Fedora-Pop-OSRemix/overlay/etc/rsyslog.d/70-fedora-pop-performance.conf" ]; then
        sudo mkdir -p /etc/rsyslog.d
        sudo cp /workspaces/Fedora-Pop-OSRemix/overlay/etc/rsyslog.d/70-fedora-pop-performance.conf \
            /etc/rsyslog.d/
        sudo systemctl restart rsyslog || true
        log_success "Rsyslog configuration installed"
    fi
    
    # Prometheus configuration (optional)
    if [ -f "/workspaces/Fedora-Pop-OSRemix/overlay/etc/prometheus/fedora-pop-os-remix.yml" ]; then
        sudo mkdir -p /etc/prometheus/rules
        sudo cp /workspaces/Fedora-Pop-OSRemix/overlay/etc/prometheus/fedora-pop-os-remix.yml \
            /etc/prometheus/ 2>/dev/null || true
        sudo cp /workspaces/Fedora-Pop-OSRemix/overlay/etc/prometheus/rules/fedora-pop-alerts.yml \
            /etc/prometheus/rules/ 2>/dev/null || true
        log_success "Prometheus configuration installed (optional)"
    fi
}

create_symlinks() {
    log_info "Creating convenient symlinks..."
    
    sudo ln -sf /usr/local/bin/fedora-pop-monitor /usr/bin/fedora-pop-monitor 2>/dev/null || true
    sudo ln -sf /usr/local/bin/game-monitor /usr/bin/game-monitor 2>/dev/null || true
    sudo ln -sf /usr/local/bin/profile-system /usr/bin/profile-system 2>/dev/null || true
    sudo ln -sf /usr/local/bin/fedora-pop-dashboard /usr/bin/fedora-pop-dashboard 2>/dev/null || true
    
    log_success "Symlinks created"
}

setup_cron_jobs() {
    log_info "Setting up optional cron jobs..."
    
    local cron_file="/etc/cron.d/fedora-pop-monitoring"
    
    sudo tee "$cron_file" > /dev/null << 'EOF'
# Fedora Pop!_OSRemix Monitoring Cron Jobs
# Automated performance profiling and log collection

# Daily performance profile (2 AM)
0 2 * * * root /usr/bin/profile-system /var/log/fedora-pop-profiles 30 >> /var/log/profile-system.log 2>&1

# Weekly detailed profile (Sunday 3 AM)
0 3 * * 0 root /usr/bin/profile-system /var/log/fedora-pop-profiles/weekly 60 >> /var/log/profile-system.log 2>&1

# Log rotation check (daily)
0 0 * * * root systemctl reload rsyslog
EOF
    
    sudo chmod 644 "$cron_file"
    log_success "Cron jobs configured"
}

create_documentation() {
    log_info "Installing documentation..."
    
    local doc_source="/workspaces/Fedora-Pop-OSRemix/docs/MONITORING_GUIDE.md"
    local doc_target="/usr/share/doc/fedora-pop-os-remix/MONITORING_GUIDE.md"
    
    if [ -f "$doc_source" ]; then
        sudo mkdir -p /usr/share/doc/fedora-pop-os-remix
        sudo cp "$doc_source" "$doc_target"
        log_success "Documentation installed"
        
        # Also copy to home
        cp "$doc_source" "$HOME/.fedora-pop-MONITORING_GUIDE.md" 2>/dev/null || true
    fi
}

verify_installation() {
    log_info "Verifying installation..."
    
    local all_good=true
    
    # Check each tool
    for cmd in fedora-pop-monitor game-monitor profile-system fedora-pop-dashboard setup-profiling; do
        if command -v "$cmd" &> /dev/null; then
            echo -e "  ${GREEN}✓${NC} $cmd"
        else
            echo -e "  ${RED}✗${NC} $cmd"
            all_good=false
        fi
    done
    
    if [ "$all_good" = true ]; then
        log_success "All tools installed successfully"
        return 0
    else
        log_error "Some tools failed to install"
        return 1
    fi
}

generate_quick_start() {
    log_info "Creating quick start guide..."
    
    cat > "$HOME/.fedora-pop-monitoring-quickstart.txt" << 'EOF'
╔═══════════════════════════════════════════════════════════╗
║   Fedora Pop!_OSRemix Monitoring Suite - Quick Start     ║
╚═══════════════════════════════════════════════════════════╝

SYSTEM MONITORING
─────────────────
Interactive system monitor (real-time dashboard):
  $ fedora-pop-monitor

Generate system profile report:
  $ profile-system /tmp/my_profile 30

Export performance report:
  $ fedora-pop-monitor --report ~/report.json


GAMING PERFORMANCE
──────────────────
Monitor gaming session (5 minutes):
  $ game-monitor --monitor --game "MyGame" --duration 300

Install MangoHUD overlay:
  $ game-monitor --install-mangohudhud

Start overlay server:
  $ game-monitor --server --port 8001


WEB DASHBOARD
─────────────
Start real-time web dashboard:
  $ fedora-pop-dashboard

Then open: http://localhost:8000


DEVELOPMENT PROFILING
─────────────────────
Setup all development profiling tools:
  $ setup-profiling

This creates ~/.fedora-pop/profiling/ with:
  - Python profiling (py-spy, cProfile, memory_profiler)
  - Go profiling (pprof)
  - Rust profiling (flamegraph)
  - Node.js profiling (clinic.js)
  - Database analysis tools


PERFORMANCE ANALYSIS
────────────────────
View help for any tool:
  $ fedora-pop-monitor --help
  $ game-monitor --help
  $ profile-system --help
  $ fedora-pop-dashboard --help

Full documentation:
  $ cat ~/.fedora-pop-MONITORING_GUIDE.md
  or
  $ man fedora-pop-os-remix-monitoring


KEYBOARD SHORTCUTS (System Monitor)
───────────────────────────────────
  q - Quit
  s - Save report to JSON
  c - Show top CPU processes
  m - Show top memory processes
  t - Show thermal information


PERFORMANCE OPTIMIZATION
──────────────────────────
1. Run profiling: profile-system
2. Review reports in ./perf_reports/
3. Launch dashboard: fedora-pop-dashboard
4. Identify bottlenecks
5. Apply optimizations
6. Re-profile to verify improvements


LOG FILES
─────────
System monitoring logs:
  /var/log/syslog
  /var/log/thermal-alerts.log
  /var/log/memory-alerts.log
  /var/log/disk-errors.log
  /var/log/performance-alerts.log

Journald logs:
  journalctl -b                    # Since boot
  journalctl -f                    # Follow in real-time
  journalctl | grep -i thermal     # Thermal events


TROUBLESHOOTING
───────────────
High CPU usage?
  $ fedora-pop-monitor          # Identify hot processes
  $ py-spy record --pid <PID>   # Profile the process

Memory leak?
  $ python -m memory_profiler script.py

Disk I/O issues?
  $ iostat -x 1 10              # Monitor I/O activity
  $ iotop -o                    # Find heavy I/O processes

Performance baseline?
  $ profile-system ./baseline 60
  # Archive for comparison

Need help?
  Read MONITORING_GUIDE.md for comprehensive documentation
EOF
    
    log_success "Quick start guide created: $HOME/.fedora-pop-monitoring-quickstart.txt"
    cat "$HOME/.fedora-pop-monitoring-quickstart.txt"
}

main() {
    print_banner
    
    # Require sudo initially
    if ! sudo -n true 2>/dev/null; then
        log_info "Requesting sudo access for installation..."
        sudo -v
    fi
    
    # Install components
    check_requirements
    install_system_monitor
    install_game_monitor
    install_profiling_suite
    install_development_profiling
    install_web_dashboard
    install_configurations
    create_symlinks
    setup_cron_jobs
    create_documentation
    
    # Verify and finalize
    verify_installation
    generate_quick_start
    
    echo ""
    echo -e "${GREEN}"
    echo "╔═══════════════════════════════════════════════════════════╗"
    echo "║   Installation Complete! 🎉                             ║"
    echo "╠═══════════════════════════════════════════════════════════╣"
    echo "║ All monitoring tools are ready to use!                   ║"
    echo "║                                                           ║"
    echo "║ Quick start:                                             ║"
    echo "║   • Monitor system: fedora-pop-monitor                   ║"
    echo "║   • Profile system: profile-system                       ║"
    echo "║   • Game monitoring: game-monitor --monitor              ║"
    echo "║   • Web dashboard: fedora-pop-dashboard                  ║"
    echo "║                                                           ║"
    echo "║ For more info:                                           ║"
    echo "║   cat ~/.fedora-pop-monitoring-quickstart.txt            ║"
    echo "║   cat ~/.fedora-pop-MONITORING_GUIDE.md                  ║"
    echo "╚═══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

main "$@"
