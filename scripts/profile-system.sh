#!/bin/bash
#
# Performance Profiling Suite for Fedora Pop!_OSRemix
# Comprehensive system profiling and benchmarking tool
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="${1:-.}/perf_reports"
DURATION="${2:-30}"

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

setup_output_dir() {
    mkdir -p "$OUTPUT_DIR"
    REPORT_DIR="$OUTPUT_DIR/report_$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$REPORT_DIR"
    log_info "Output directory: $REPORT_DIR"
}

check_requirements() {
    local required_tools=("perf" "dmidecode" "lscpu")
    local missing=()
    
    for tool in "${required_tools[@]}"; do
        if ! command -v "$tool" &> /dev/null; then
            missing+=("$tool")
        fi
    done
    
    if [ ${#missing[@]} -gt 0 ]; then
        log_warning "Missing tools: ${missing[*]}"
        log_info "Installing dependencies..."
        sudo dnf install -y linux-tools perf sysstat 2>/dev/null || true
    fi
}

profile_cpu() {
    log_info "Starting CPU profiling for ${DURATION}s..."
    
    if command -v perf &> /dev/null; then
        sudo perf record -F 99 -a -g sleep "$DURATION" -o "$REPORT_DIR/perf.data" 2>/dev/null || {
            log_warning "perf record failed, using fallback"
        }
        
        if [ -f "$REPORT_DIR/perf.data" ]; then
            sudo perf report -i "$REPORT_DIR/perf.data" --stdio > "$REPORT_DIR/cpu_profile.txt" 2>&1
            sudo chown "$(id -u):$(id -g)" "$REPORT_DIR/perf.data" "$REPORT_DIR/cpu_profile.txt"
            log_success "CPU profiling completed"
        fi
    else
        log_warning "perf not available, skipping CPU profiling"
    fi
}

profile_memory() {
    log_info "Starting memory profiling for ${DURATION}s..."
    
    # Use sar if available
    if command -v sar &> /dev/null; then
        sar -r 1 "$DURATION" > "$REPORT_DIR/memory_profile.txt" 2>&1 || true
        log_success "Memory profiling completed"
    fi
    
    # Detailed memory usage
    ps aux --sort=-%mem | head -20 > "$REPORT_DIR/top_memory_processes.txt"
    
    # Memory cgroups info
    if [ -d /proc/cgroups ]; then
        cat /proc/cgroups > "$REPORT_DIR/cgroups.txt"
    fi
}

profile_disk_io() {
    log_info "Starting disk I/O profiling for ${DURATION}s..."
    
    # iostat profiling
    if command -v iostat &> /dev/null; then
        iostat -x 1 "$DURATION" > "$REPORT_DIR/disk_io_profile.txt" 2>&1
        log_success "Disk I/O profiling completed"
    fi
    
    # Disk usage
    df -h > "$REPORT_DIR/disk_usage.txt"
    du -sh /* 2>/dev/null | sort -rh | head -20 > "$REPORT_DIR/disk_usage_toplevel.txt"
}

profile_network() {
    log_info "Starting network profiling for ${DURATION}s..."
    
    # netstat summary
    netstat -s > "$REPORT_DIR/netstat_summary.txt" 2>/dev/null || ss -s > "$REPORT_DIR/netstat_summary.txt"
    
    # Network interfaces
    if command -v netstat &> /dev/null; then
        netstat -i > "$REPORT_DIR/network_interfaces.txt" 2>/dev/null || ss -i > "$REPORT_DIR/network_interfaces.txt"
    fi
    
    # Active connections
    ss -tanp > "$REPORT_DIR/active_connections.txt" 2>/dev/null || netstat -tanp > "$REPORT_DIR/active_connections.txt"
}

profile_system_stats() {
    log_info "Collecting system statistics..."
    
    # CPU info
    lscpu > "$REPORT_DIR/cpu_info.txt"
    
    # Memory info
    free -h > "$REPORT_DIR/memory_info.txt"
    
    # Uptime and load
    uptime > "$REPORT_DIR/uptime.txt"
    
    # Processes
    ps aux > "$REPORT_DIR/process_list.txt"
    
    # System limits
    ulimit -a > "$REPORT_DIR/system_limits.txt"
    
    # Kernel version
    uname -a > "$REPORT_DIR/kernel_info.txt"
    
    # DMI info
    if [ -r /sys/firmware/dmi/tables/DMI ]; then
        sudo dmidecode > "$REPORT_DIR/dmi_info.txt" 2>/dev/null || true
    fi
}

profile_thermal() {
    log_info "Collecting thermal information..."
    
    # Thermal zones
    for zone in /sys/class/thermal/thermal_zone*/; do
        if [ -d "$zone" ]; then
            zonename=$(basename "$zone")
            temp=$(cat "${zone}temp" 2>/dev/null || echo "N/A")
            echo "$zonename: $temp" >> "$REPORT_DIR/thermal_info.txt"
        fi
    done
    
    # Fan info
    if command -v sensors &> /dev/null; then
        sensors >> "$REPORT_DIR/thermal_info.txt" 2>&1 || true
    fi
}

profile_gpu() {
    log_info "Checking GPU information..."
    
    if command -v nvidia-smi &> /dev/null; then
        nvidia-smi > "$REPORT_DIR/nvidia_gpu_info.txt"
        nvidia-smi --query-gpu=index,name,driver_version,compute_cap --format=csv >> "$REPORT_DIR/nvidia_gpu_info.txt"
    elif command -v glxinfo &> /dev/null; then
        glxinfo | head -50 > "$REPORT_DIR/gpu_info.txt"
    fi
}

generate_summary_report() {
    log_info "Generating summary report..."
    
    local report_file="$REPORT_DIR/SUMMARY.txt"
    
    {
        echo "========================================"
        echo "FEDORA POP!_OSREMIX PERFORMANCE PROFILE"
        echo "========================================"
        echo ""
        echo "Generated: $(date)"
        echo "Duration: ${DURATION}s"
        echo ""
        
        echo "SYSTEM INFORMATION"
        echo "=================="
        cat "$REPORT_DIR/kernel_info.txt" 2>/dev/null || echo "N/A"
        echo ""
        
        echo "CPU INFORMATION"
        echo "==============="
        head -10 "$REPORT_DIR/cpu_info.txt" 2>/dev/null || echo "N/A"
        echo ""
        
        echo "MEMORY INFORMATION"
        echo "=================="
        cat "$REPORT_DIR/memory_info.txt" 2>/dev/null || echo "N/A"
        echo ""
        
        echo "DISK USAGE"
        echo "=========="
        head -10 "$REPORT_DIR/disk_usage.txt" 2>/dev/null || echo "N/A"
        echo ""
        
        echo "TOP MEMORY PROCESSES"
        echo "===================="
        head -10 "$REPORT_DIR/top_memory_processes.txt" 2>/dev/null || echo "N/A"
        echo ""
        
        echo "THERMAL INFO"
        echo "============"
        head -10 "$REPORT_DIR/thermal_info.txt" 2>/dev/null || echo "N/A"
        echo ""
        
        echo "FILES GENERATED"
        echo "==============="
        ls -1 "$REPORT_DIR" | grep -v "^perf.data"
        
    } > "$report_file"
    
    log_success "Summary report: $report_file"
}

generate_json_report() {
    log_info "Generating JSON report..."
    
    local json_file="$REPORT_DIR/profile_data.json"
    
    {
        echo "{"
        echo "  \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\","
        echo "  \"duration_seconds\": $DURATION,"
        echo "  \"system\": {"
        
        # CPU info
        echo "    \"cpu\": {"
        echo "      \"cores\": $(lscpu | grep '^CPU(s):' | awk '{print $NF}'),"
        echo "      \"model\": \"$(lscpu | grep 'Model name:' | cut -d':' -f2 | sed 's/^[ \t]*//')\""
        echo "    },"
        
        # Memory info
        echo "    \"memory\": {"
        local mem_total=$(free -b | awk 'NR==2 {print $2}')
        echo "      \"total_bytes\": $mem_total"
        echo "    }"
        
        echo "  },"
        echo "  \"files\": ["
        
        local files=()
        while IFS= read -r file; do
            files+=("\"$file\"")
        done < <(ls -1 "$REPORT_DIR" | grep -v "^perf.data\|profile_data.json")
        
        IFS=, echo "    $(IFS=, echo "${files[*]}")"
        
        echo "  ]"
        echo "}"
    } > "$json_file"
    
    log_success "JSON report: $json_file"
}

profile_application() {
    local app_type="$1"
    
    log_info "Setting up profiling for $app_type applications..."
    
    case "$app_type" in
        python)
            mkdir -p "$REPORT_DIR/python_profiling"
            cat > "$REPORT_DIR/python_profiling/setup.sh" << 'EOF'
#!/bin/bash
# Profile Python application with py-spy or cProfile

APP_PID="${1:?Usage: $0 <pid>}"

if command -v py-spy &> /dev/null; then
    py-spy record -o profile.svg -d 30 -p "$APP_PID"
else
    echo "py-spy not found. Install with: pip install py-spy"
fi
EOF
            chmod +x "$REPORT_DIR/python_profiling/setup.sh"
            ;;
        
        go)
            mkdir -p "$REPORT_DIR/go_profiling"
            cat > "$REPORT_DIR/go_profiling/profile.sh" << 'EOF'
#!/bin/bash
# Profile Go application with pprof

BINARY="${1:?Usage: $0 <binary>}"
PPROF_PORT=6060

$BINARY &
APP_PID=$!

sleep 2

# CPU profile
go tool pprof -http=:8080 "http://localhost:$PPROF_PORT/debug/pprof/profile?seconds=30"

kill $APP_PID
EOF
            chmod +x "$REPORT_DIR/go_profiling/profile.sh"
            ;;
        
        rust)
            mkdir -p "$REPORT_DIR/rust_profiling"
            cat > "$REPORT_DIR/rust_profiling/profile.sh" << 'EOF'
#!/bin/bash
# Profile Rust application

BINARY="${1:?Usage: $0 <binary>}"

# Requires: cargo install flamegraph
cargo flamegraph --bin "$(basename "$BINARY")" -- < /dev/null
EOF
            chmod +x "$REPORT_DIR/rust_profiling/profile.sh"
            ;;
        
        nodejs)
            mkdir -p "$REPORT_DIR/nodejs_profiling"
            cat > "$REPORT_DIR/nodejs_profiling/setup.sh" << 'EOF'
#!/bin/bash
# Profile Node.js application

APP_FILE="${1:?Usage: $0 <app.js>}"

# Using clinic.js
npm install -g clinic

clinic doctor -- node "$APP_FILE"
EOF
            chmod +x "$REPORT_DIR/nodejs_profiling/setup.sh"
            ;;
    esac
}

main() {
    echo -e "${BLUE}"
    echo "╔═══════════════════════════════════════════════════╗"
    echo "║   Fedora Pop!_OSRemix Performance Profiling      ║"
    echo "╚═══════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    setup_output_dir
    check_requirements
    
    log_info "Starting comprehensive system profiling..."
    
    # Run profiling tasks
    profile_system_stats
    profile_cpu
    profile_memory
    profile_disk_io
    profile_network
    profile_thermal
    profile_gpu
    
    # Setup application profiling
    profile_application "python"
    profile_application "go"
    profile_application "rust"
    profile_application "nodejs"
    
    # Generate reports
    generate_summary_report
    generate_json_report
    
    echo ""
    log_success "Profiling completed!"
    log_info "Report directory: $REPORT_DIR"
    log_info "View summary: cat $REPORT_DIR/SUMMARY.txt"
}

main "$@"
