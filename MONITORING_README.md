# Fedora Pop!_OSRemix Comprehensive Monitoring & Performance Dashboard

A complete system monitoring and performance profiling suite for Fedora Pop!_OSRemix, designed for real-time observation, gaming optimization, development profiling, and performance analysis.

## 📋 Features Overview

### 1. **System Monitor App** (`fedora-pop-monitor`)
- 🎨 Real-time curses-based dashboard
- 📊 CPU (per-core), RAM, disk, network, thermal monitoring
- 🎯 Color-coded alerts (green/yellow/red)
- 📈 60-second performance graphs
- 🏆 Top processes by CPU/memory
- 💾 JSON report export
- ⌨️ Interactive keyboard shortcuts

### 2. **Gaming Performance Monitor** (`game-monitor`)
- 🎮 FPS monitoring and tracking
- 🖥️ GPU stats (NVIDIA compatible)
- 🌡️ Thermal throttling detection
- 📉 Frame time analysis (latency percentiles)
- 💾 Session recording and history
- 🎙️ MangoHUD overlay integration
- 🔧 Performance optimization metrics

### 3. **Performance Profiling Suite** (`profile-system`)
- 🔬 CPU profiling with flamegraph support
- 💾 Memory profiling and leak detection
- 📀 Disk I/O analysis
- 🌐 Network performance analysis
- 🌡️ Thermal monitoring
- 📋 Automated report generation
- 📊 Comparative benchmarking

### 4. **Development Profiling Tools** (`setup-profiling`)
- 🐍 Python: cProfile, py-spy, memory_profiler
- 🔵 Go: pprof, flamegraph support
- 🦀 Rust: flamegraph, perf integration
- 📦 Node.js: clinic.js, autocannon
- 🗄️ Database: PostgreSQL pgBadger, MySQL analysis
- 🐳 Container: Docker stats monitoring

### 5. **Web Dashboard** (`fedora-pop-dashboard`)
- 🌐 Browser-based real-time monitoring
- 📊 Interactive Plotly graphs
- 🔄 Real-time WebSocket updates
- 📱 Responsive mobile-friendly design
- 💾 JSON export functionality
- 🎨 Color-coded performance indicators
- 📈 1-hour historical data

### 6. **Logging & Metrics**
- 📝 Journald structured logging
- 🚨 Rsyslog alert categorization
- 📊 Prometheus metrics export
- 🔔 Automatic alert rules
- 📋 Performance counter logging

### 7. **CI/CD Integration**
- 🏗️ GitHub Actions workflow
- 📈 Automatic baseline establishment
- 🔍 Regression detection
- 📊 Performance trending
- 🎯 Automated profiling

## 🚀 Quick Start

### Installation

```bash
# Download and run installation script
cd /workspaces/Fedora-Pop-OSRemix
chmod +x scripts/install-monitoring-suite.sh
./scripts/install-monitoring-suite.sh
```

### Basic Usage

```bash
# Interactive system monitoring
fedora-pop-monitor

# Generate performance profile
profile-system /tmp/my_profile 30

# Monitor gaming session
game-monitor --monitor --game "MyGame" --duration 300

# Start web dashboard
fedora-pop-dashboard
```

## 📚 Detailed Documentation

### System Monitor Usage

```bash
# Launch interactive dashboard
fedora-pop-monitor

# Generate report
fedora-pop-monitor --report ~/report.json
```

**Keyboard Shortcuts:**
- `q` - Quit
- `s` - Save report to JSON
- `c` - Show top CPU processes
- `m` - Show top memory processes
- `t` - Show thermal information

### Gaming Monitor Usage

```bash
# Monitor 5-minute gaming session
game-monitor --monitor --game "Cyberpunk2077" --duration 300

# Install MangoHUD overlay
game-monitor --install-mangohudhud

# Start overlay server
game-monitor --server --port 8001
```

### Performance Profiling

```bash
# System profile (CPU, memory, disk, network, thermal)
profile-system /tmp/profile 60

# Review report
cat /tmp/profile/SUMMARY.txt

# Export to JSON
cat /tmp/profile/profile_data.json
```

### Development Profiling Setup

```bash
# Setup all development tools
setup-profiling

# Access tools in ~/.fedora-pop/profiling/
ls ~/.fedora-pop/profiling/
```

**Available Helpers:**
- `python/profile_app.py` - Python profiling wrapper
- `go/profile.sh` - Go pprof helper
- `rust/profile.sh` - Rust flamegraph
- `nodejs/profile.sh` - Node.js profiling
- `database/postgres_profile.sql` - PostgreSQL analysis
- `database/mysql_profile.sql` - MySQL analysis

### Web Dashboard

```bash
# Start dashboard
fedora-pop-dashboard

# Access at http://localhost:8000
# Or custom port: fedora-pop-dashboard --port 8080
```

**API Endpoints:**
- `GET /api/metrics` - Current metrics snapshot
- `GET /api/history` - Historical data (last 1 hour)
- `GET /api/export` - Download as JSON

## 📊 Performance Baselines

### Understanding Results

#### CPU Usage
- **0-30%**: Normal operation
- **30-70%**: Active use
- **70%+**: Potential bottleneck

#### Memory Usage
- **<50%**: Good
- **50-80%**: Monitor closely
- **80%+**: Consider optimization

#### Disk Usage
- **<80%**: Normal
- **80-90%**: Monitor
- **90%+**: Critical

#### Thermal
- **Idle: 30-50°C**: Normal
- **Load: 50-80°C**: Normal
- **80-95°C**: High
- **95%+°C**: Critical

## 🎮 Gaming Optimization Guide

### Pre-Gaming Checklist

```bash
# 1. Check thermal status
fedora-pop-monitor  # Monitor temperature

# 2. Close background processes
# Kill unnecessary applications

# 3. Set performance mode
# Check governor settings

# 4. Start monitoring
game-monitor --monitor --game "MyGame" --duration 300
```

### Performance Targets

- **60+ FPS @ 1080p**: Excellent
- **45-60 FPS @ 1440p**: Good
- **30+ FPS @ 4K**: Playable
- **<30 FPS**: Needs optimization

### Frame Time Analysis

- **P99 <16.7ms @ 60 FPS**: Smooth
- **P99 <33.3ms @ 30 FPS**: Acceptable
- **Spikes >50ms**: Likely stutter

## 🔧 Optimization Tips

### CPU Optimization
```bash
# Check frequency scaling
cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor

# Pin process to cores
taskset -pc 0-3 <PID>
```

### Memory Optimization
```bash
# Check for leaks
valgrind --leak-check=full ./app

# Monitor swap usage
free -h
```

### Disk Optimization
```bash
# Trim filesystem
fstrim -v /

# Enable noatime
mount -o remount,noatime /
```

### Network Optimization
```bash
# TCP tuning
sysctl -w net.ipv4.tcp_rmem="4096 87380 134217728"
```

## 📋 Generated Reports

### Profile Report Structure

```
perf_reports/
├── report_<timestamp>/
│   ├── SUMMARY.txt              # Executive summary
│   ├── profile_data.json        # Complete data
│   ├── cpu_profile.txt          # CPU analysis
│   ├── memory_profile.txt       # Memory analysis
│   ├── disk_io_profile.txt      # Disk I/O data
│   ├── network_interfaces.txt   # Network status
│   ├── thermal_info.txt         # Temperature data
│   ├── cpu_info.txt             # CPU specifications
│   ├── memory_info.txt          # Memory capacity
│   └── top_memory_processes.txt # Top consumers
```

## 🔍 Troubleshooting

### High CPU Usage

```bash
# 1. Identify process
fedora-pop-monitor  # View top processes

# 2. Profile with py-spy
py-spy record --pid <PID> -o profile.svg

# 3. Analyze results
# Check flamegraph.svg in browser
```

### Memory Leaks

```bash
# Using valgrind
valgrind --leak-check=full --show-leak-kinds=all ./app

# Using Python memory_profiler
python -m memory_profiler script.py
```

### Disk I/O Issues

```bash
# Monitor I/O activity
iostat -x 1 10

# Find heavy I/O processes
iotop -o

# Check disk errors
dmesg | grep -i error
```

## 📡 CI/CD Integration

### GitHub Actions

The included workflow (`performance-monitoring.yml`) provides:

1. **Automatic baseline establishment** - Daily at 2 AM
2. **Regression detection** - On pull requests
3. **Comprehensive profiling** - Scheduled weekly
4. **Artifact archival** - 30-day retention
5. **Performance comments** - On PR discussions

### Usage in Workflows

```yaml
- name: Establish performance baseline
  run: |
    chmod +x scripts/ci-performance-baseline.sh
    ./scripts/ci-performance-baseline.sh .github/baselines establish

- name: Detect regressions
  run: |
    ./scripts/ci-performance-baseline.sh .github/baselines detect
```

## 📦 Installation Methods

### Method 1: Automated Installation

```bash
./scripts/install-monitoring-suite.sh
```

### Method 2: Manual Installation

```bash
# System monitor
sudo cp overlay/usr/bin/fedora-pop-monitor /usr/bin/

# Game monitor
sudo cp overlay/usr/bin/game-monitor /usr/bin/

# Profiling suite
sudo cp scripts/profile-system.sh /usr/bin/

# Web dashboard
sudo cp scripts/web-dashboard.sh /usr/bin/

# Configuration files
sudo cp overlay/etc/journald.d/* /etc/journald.d/
sudo cp overlay/etc/rsyslog.d/* /etc/rsyslog.d/
```

## 🔐 Security Notes

- All monitoring tools use standard system APIs
- No external data collection or telemetry
- Local reporting only (no cloud uploads)
- Configurable log retention policies
- Read-only monitoring mode available

## 📞 Support

For issues or questions:

1. **Quick Help**: `fedora-pop-monitor --help`
2. **Full Guide**: `cat ~/.fedora-pop-MONITORING_GUIDE.md`
3. **Man Pages**: `man fedora-pop-os-remix-monitoring`
4. **Report Issue**: Include performance profile from `profile-system`

## 📄 License

Part of Fedora Pop!_OSRemix project. See LICENSE file for details.

## 🤝 Contributing

Contributions welcome! Areas for improvement:

- Additional language profiling support
- Enhanced visualization options
- Mobile app integration
- Cloud metrics export
- Advanced anomaly detection

## 📊 Version History

**v1.0** (Initial Release)
- System Monitor App
- Gaming Performance Monitor
- Performance Profiling Suite
- Development Profiling Tools
- Web Dashboard
- Comprehensive Documentation
- CI/CD Integration

---

**Happy Monitoring!** 🎉

For the most up-to-date information, see `docs/MONITORING_GUIDE.md`
