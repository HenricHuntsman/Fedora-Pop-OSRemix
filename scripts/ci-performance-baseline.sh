#!/bin/bash
#
# CI/CD Performance Baseline Establishment and Regression Detection
# Integrates with GitHub Actions, GitLab CI, and other CI/CD systems
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASELINE_DIR="${1:-.github/performance-baselines}"
ACTION="${2:-establish}"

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

establish_baseline() {
    log_info "Establishing performance baseline..."
    
    mkdir -p "$BASELINE_DIR"
    
    # Run system profile
    local profile_dir="${BASELINE_DIR}/baseline_$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$profile_dir"
    
    log_info "Running 60-second system profile..."
    if command -v profile-system &> /dev/null; then
        profile-system "$profile_dir" 60 || {
            log_warning "profile-system not available, using fallback"
            profile_system_fallback "$profile_dir"
        }
    else
        profile_system_fallback "$profile_dir"
    fi
    
    # Extract key metrics
    extract_baseline_metrics "$profile_dir"
    
    # Create baseline summary
    local baseline_file="${BASELINE_DIR}/baseline.json"
    generate_baseline_json "$profile_dir" > "$baseline_file"
    
    log_success "Baseline established: $baseline_file"
    cat "$baseline_file"
}

profile_system_fallback() {
    local output_dir="$1"
    
    # CPU info
    lscpu > "$output_dir/cpu_info.txt"
    
    # Memory info
    free -h > "$output_dir/memory_info.txt"
    
    # Disk usage
    df -h > "$output_dir/disk_usage.txt"
    
    # Top processes
    ps aux --sort=-%cpu | head -20 > "$output_dir/top_cpu_processes.txt"
    ps aux --sort=-%mem | head -20 > "$output_dir/top_mem_processes.txt"
    
    # Uptime and load
    uptime > "$output_dir/uptime.txt"
    
    # Network interfaces
    ip addr > "$output_dir/network_interfaces.txt" 2>/dev/null || ifconfig > "$output_dir/network_interfaces.txt"
}

extract_baseline_metrics() {
    local profile_dir="$1"
    
    log_info "Extracting baseline metrics..."
    
    # Extract CPU info
    if [ -f "$profile_dir/cpu_info.txt" ]; then
        grep -E "CPU\(s\)|Model name|CPU MHz" "$profile_dir/cpu_info.txt" > "$profile_dir/cpu_metrics.txt" || true
    fi
    
    # Extract memory info
    if [ -f "$profile_dir/memory_info.txt" ]; then
        head -1 "$profile_dir/memory_info.txt" > "$profile_dir/memory_metrics.txt"
    fi
    
    # Extract disk usage
    if [ -f "$profile_dir/disk_usage.txt" ]; then
        grep "^/" "$profile_dir/disk_usage.txt" > "$profile_dir/disk_metrics.txt" || true
    fi
}

generate_baseline_json() {
    local profile_dir="$1"
    
    local cpu_cores=$(lscpu | grep '^CPU(s):' | awk '{print $NF}')
    local mem_total=$(free -b | awk 'NR==2 {print $2}')
    local disk_total=$(df / | awk 'NR==2 {print $2}')
    
    cat << EOF
{
  "timestamp": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "baseline_id": "$(uuidgen 2>/dev/null || echo 'baseline-$(date +%s)')",
  "system": {
    "cpu": {
      "cores": $cpu_cores,
      "model": "$(lscpu | grep 'Model name:' | cut -d':' -f2 | sed 's/^[ \t]*//' || echo 'unknown')"
    },
    "memory": {
      "total_bytes": $mem_total
    },
    "disk": {
      "total_bytes": $((disk_total * 1024))
    }
  },
  "thresholds": {
    "cpu_usage_percent": {
      "warning": 70,
      "critical": 85
    },
    "memory_usage_percent": {
      "warning": 75,
      "critical": 90
    },
    "disk_usage_percent": {
      "warning": 80,
      "critical": 95
    },
    "disk_io_mbs": {
      "warning": 300,
      "critical": 500
    },
    "network_mbs": {
      "warning": 500,
      "critical": 800
    },
    "temperature_celsius": {
      "warning": 80,
      "critical": 95
    }
  },
  "profile_directory": "$profile_dir"
}
EOF
}

detect_regression() {
    log_info "Detecting performance regressions..."
    
    local baseline_file="${BASELINE_DIR}/baseline.json"
    
    if [ ! -f "$baseline_file" ]; then
        log_error "Baseline file not found: $baseline_file"
        return 1
    fi
    
    local regression_found=false
    
    # Check CPU usage
    if command -v psutil &> /dev/null 2>&1; then
        local cpu_usage=$(python3 -c "import psutil; print(psutil.cpu_percent())")
        local cpu_threshold=$(grep -o '"warning": [0-9]*' "$baseline_file" | head -1 | grep -o '[0-9]*')
        
        log_info "CPU usage: ${cpu_usage}% (threshold: ${cpu_threshold}%)"
        
        if (( $(echo "$cpu_usage > $cpu_threshold" | bc -l) )); then
            log_warning "CPU usage exceeds baseline warning threshold"
            regression_found=true
        fi
    fi
    
    # Check memory usage
    if command -v free &> /dev/null; then
        local mem_usage=$(free | awk 'NR==2{printf "%.0f", $3/$2 * 100}')
        
        log_info "Memory usage: ${mem_usage}%"
        
        if [ "$mem_usage" -gt 75 ]; then
            log_warning "Memory usage exceeds baseline warning threshold"
            regression_found=true
        fi
    fi
    
    # Check disk usage
    if command -v df &> /dev/null; then
        local disk_usage=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')
        
        log_info "Disk usage: ${disk_usage}%"
        
        if [ "$disk_usage" -gt 85 ]; then
            log_warning "Disk usage exceeds baseline warning threshold"
            regression_found=true
        fi
    fi
    
    if [ "$regression_found" = true ]; then
        log_error "Performance regression detected"
        return 1
    else
        log_success "No significant performance regressions detected"
        return 0
    fi
}

generate_report() {
    log_info "Generating performance report..."
    
    local report_file="${BASELINE_DIR}/performance_report.txt"
    
    {
        echo "╔═══════════════════════════════════════════════════╗"
        echo "║   Performance Baseline Report                    ║"
        echo "╚═══════════════════════════════════════════════════╝"
        echo ""
        echo "Generated: $(date)"
        echo "Baseline Directory: $BASELINE_DIR"
        echo ""
        
        if [ -f "${BASELINE_DIR}/baseline.json" ]; then
            echo "BASELINE CONFIGURATION"
            echo "======================"
            cat "${BASELINE_DIR}/baseline.json" | python3 -m json.tool 2>/dev/null || cat "${BASELINE_DIR}/baseline.json"
            echo ""
        fi
        
        echo "CURRENT SYSTEM METRICS"
        echo "====================="
        echo ""
        echo "CPU Information:"
        lscpu | head -5
        echo ""
        
        echo "Memory Usage:"
        free -h | head -2
        echo ""
        
        echo "Disk Usage:"
        df -h | grep "^/"
        echo ""
        
        echo "Load Average:"
        uptime
        echo ""
        
    } | tee "$report_file"
    
    log_success "Report saved: $report_file"
}

compare_baselines() {
    log_info "Comparing against previous baselines..."
    
    local current_baseline="${BASELINE_DIR}/baseline.json"
    local previous_baseline="${BASELINE_DIR}/baseline_previous.json"
    
    if [ ! -f "$current_baseline" ]; then
        log_warning "Current baseline not found"
        return 1
    fi
    
    if [ ! -f "$previous_baseline" ]; then
        log_info "No previous baseline available for comparison"
        return 0
    fi
    
    # Simple comparison
    if ! diff -q "$current_baseline" "$previous_baseline" > /dev/null 2>&1; then
        log_warning "Baseline configuration has changed"
        
        echo "Differences:"
        diff "$previous_baseline" "$current_baseline" || true
    else
        log_success "Baseline configuration unchanged"
    fi
}

export_metrics() {
    log_info "Exporting metrics for external systems..."
    
    local export_file="${BASELINE_DIR}/metrics.json"
    
    {
        echo "{"
        echo "  \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\","
        echo "  \"system\": {"
        echo "    \"cpu_cores\": $(lscpu | grep '^CPU(s):' | awk '{print $NF}'),"
        echo "    \"cpu_usage_percent\": $(python3 -c 'import psutil; print(psutil.cpu_percent())' 2>/dev/null || echo '0'),"
        echo "    \"memory_total_mb\": $(($(free -b | awk 'NR==2 {print $2}') / 1024 / 1024)),"
        echo "    \"memory_used_mb\": $(($(free -b | awk 'NR==2 {print $3}') / 1024 / 1024)),"
        echo "    \"memory_usage_percent\": $(free | awk 'NR==2{printf "%.0f", $3/$2 * 100}'),"
        echo "    \"disk_usage_percent\": $(df / | awk 'NR==2 {print $5}' | sed 's/%//'), "
        echo "    \"load_average\": \"$(uptime | grep -oP 'load average: \K.+' || echo '0.0, 0.0, 0.0')\","
        echo "    \"processes_running\": $(ps aux | wc -l)"
        echo "  },"
        echo "  \"timestamp_unix\": $(date +%s)"
        echo "}"
    } > "$export_file"
    
    log_success "Metrics exported: $export_file"
}

github_actions_output() {
    log_info "Generating GitHub Actions output..."
    
    local metrics_file="${BASELINE_DIR}/metrics.json"
    
    if [ -f "$metrics_file" ]; then
        # Extract metrics for GitHub output
        local cpu_usage=$(python3 -c "import json; print(json.load(open('$metrics_file'))['system']['cpu_usage_percent'])")
        local mem_usage=$(python3 -c "import json; print(json.load(open('$metrics_file'))['system']['memory_usage_percent'])")
        local disk_usage=$(python3 -c "import json; print(json.load(open('$metrics_file'))['system']['disk_usage_percent'])")
        
        echo "cpu_usage=$cpu_usage" >> $GITHUB_OUTPUT 2>/dev/null || true
        echo "memory_usage=$mem_usage" >> $GITHUB_OUTPUT 2>/dev/null || true
        echo "disk_usage=$disk_usage" >> $GITHUB_OUTPUT 2>/dev/null || true
    fi
}

usage() {
    cat << EOF
Usage: $0 [baseline_dir] [action]

Actions:
  establish       - Establish a new performance baseline
  detect          - Detect performance regressions
  compare         - Compare against previous baseline
  export          - Export metrics for external systems
  report          - Generate performance report
  github-output   - Export metrics for GitHub Actions

Examples:
  $0 .github/baselines establish
  $0 .github/baselines detect
  $0 .github/baselines compare
  $0 .github/baselines export

Environment Variables:
  GITHUB_OUTPUT   - GitHub Actions output file (auto-detected)

EOF
}

main() {
    case "$ACTION" in
        establish)
            establish_baseline
            generate_report
            ;;
        detect)
            detect_regression
            ;;
        compare)
            compare_baselines
            ;;
        export)
            export_metrics
            github_actions_output
            ;;
        report)
            generate_report
            ;;
        github-output)
            github_actions_output
            ;;
        *)
            usage
            exit 1
            ;;
    esac
}

main "$@"
