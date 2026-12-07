# Fedora Pop!_OSRemix Comprehensive Monitoring Guide

## Overview

The Fedora Pop!_OSRemix monitoring and performance dashboard provides a complete suite of tools for system observation, performance profiling, and optimization. This guide covers all monitoring tools and best practices.

## Table of Contents

1. [Quick Start](#quick-start)
2. [System Monitor App](#system-monitor-app)
3. [Gaming Performance Monitor](#gaming-performance-monitor)
4. [Performance Profiling](#performance-profiling)
5. [Development Profiling](#development-profiling)
6. [Web Dashboard](#web-dashboard)
7. [Logging & Metrics](#logging--metrics)
8. [Baseline Interpretation](#baseline-interpretation)
9. [Optimization Recommendations](#optimization-recommendations)
10. [Troubleshooting](#troubleshooting)

---

## Quick Start

### Install Monitoring Tools

```bash
# Install system monitor
chmod +x overlay/usr/bin/fedora-pop-monitor
sudo cp overlay/usr/bin/fedora-pop-monitor /usr/bin/

# Install game monitor
chmod +x overlay/usr/bin/game-monitor
sudo cp overlay/usr/bin/game-monitor /usr/bin/

# Install profiling suite
chmod +x scripts/profile-system.sh
sudo cp scripts/profile-system.sh /usr/local/bin/

# Install development profiling setup
chmod +x scripts/setup-profiling.sh
sudo cp scripts/setup-profiling.sh /usr/local/bin/

# Install web dashboard
chmod +x scripts/web-dashboard.sh
sudo cp scripts/web-dashboard.sh /usr/local/bin/
```

### Quick Monitoring Commands

```bash
# Launch interactive system monitor
fedora-pop-monitor

# Generate system profile report
profile-system.sh

# Start web dashboard
web-dashboard.sh

# Monitor gaming session
game-monitor --monitor --game "MyGame" --duration 300
```

---

## System Monitor App

The **fedora-pop-monitor** is a lightweight, real-time system monitoring dashboard using Python + curses.

### Features

- **Real-time metrics**: CPU (per-core), RAM, disk, network, thermal
- **Color-coded alerts**: Green (OK), Yellow (Warning), Red (Critical)
- **Performance graphs**: 60-second historical data
- **Top processes**: By CPU usage or memory consumption
- **Keyboard shortcuts**: For interactive drill-down
- **JSON export**: Save reports for analysis

### Usage

#### Interactive Mode

```bash
fedora-pop-monitor
```

**Available Commands:**
- `q`: Quit
- `s`: Save current report to JSON
- `c`: View top processes by CPU
- `m`: View top processes by memory
- `t`: Show temperature information

#### Report Generation Mode

```bash
fedora-pop-monitor --report ~/my_report.json
```

This collects 10 seconds of data and saves to a JSON file.

### Display Sections

#### CPU Section
Shows average CPU usage and per-core breakdown with current frequency.

**Interpretation:**
- 0-30%: Normal operation
- 30-70%: Active use
- 70%+: Potential bottleneck

#### Memory Section
Displays RAM and swap usage with capacity information.

**Interpretation:**
- <50%: Good
- 50-80%: Monitor closely
- 80%+: Consider additional RAM or process optimization

#### Disk Section
Shows I/O rates and partition usage.

**Interpretation:**
- Read/Write <50 MB/s: Normal
- 50-200 MB/s: Heavy I/O activity
- 200%+: Potential disk bottleneck

#### Network Section
Displays throughput and interface status.

#### Top Processes
Shows resource-hungry processes for optimization focus.

---

## Gaming Performance Monitor

The **game-monitor** tracks gaming session performance with FPS estimation, GPU monitoring, and thermal tracking.

### Features

- Real-time FPS estimation
- GPU usage and memory monitoring (NVIDIA)
- Frame time analysis (p99 latency)
- Thermal throttling detection
- Performance recording and historical analysis
- MangoHUD integration

### Usage

#### Monitor Gaming Session

```bash
# Monitor 5-minute gaming session
game-monitor --monitor --game "Cyberpunk2077" --duration 300

# Default 300-second session
game-monitor --monitor --game "MyGame"
```

#### Install MangoHUD Overlay

```bash
game-monitor --install-mangohudhud

# Then run games with overlay
MANGOHUD=1 ./game
```

#### Start Overlay Server

```bash
game-monitor --server --port 8001
```

Access at: `http://localhost:8001/stats`

### Gaming Session Report

After monitoring, reports saved to `~/.fedora-pop/gaming/`

**Report Contents:**
- Average FPS, min/max, p1/p5 percentiles
- Frame time analysis (p99 latency)
- GPU usage statistics
- Peak temperature
- Session duration

### Performance Benchmarks

**Acceptable Gaming Performance:**
- 60+ FPS @ 1080p: Excellent
- 45-60 FPS @ 1440p: Good
- 30+ FPS @ 4K: Playable
- <30 FPS: Optimize graphics

**Frame Time Targets:**
- P99 <16.7ms @ 60 FPS: Smooth
- P99 <33.3ms @ 30 FPS: Acceptable
- Spikes >50ms: Likely stutter

---

## Performance Profiling

The **profile-system.sh** script provides comprehensive system profiling across CPU, memory, disk, network, and thermal subsystems.

### Usage

```bash
profile-system.sh [output_dir] [duration_seconds]

# Default: 30-second profile in ./perf_reports
profile-system.sh

# Custom: 60-second profile in /tmp/perf
profile-system.sh /tmp/perf 60
```

### Generated Reports

#### CPU Profile
- Flamegraph representation (if perf tools available)
- Call stack analysis
- Top function time consumption

**Interpretation:**
- Identify hot spots in applications
- Find unnecessary busy-waiting
- Spot synchronization contention

#### Memory Profile
- Real-time memory usage trends
- Top memory consumers
- Memory growth patterns

**Interpretation:**
- Detect memory leaks
- Identify inefficient allocations
- Monitor swap usage

#### Disk I/O Profile
- Read/write throughput
- I/O operation counts
- Per-device statistics

**Interpretation:**
- Identify I/O bottlenecks
- Find unnecessary disk operations
- Optimize caching strategies

#### Network Profile
- Connection statistics
- Throughput per interface
- Error and dropped packet counts

**Interpretation:**
- Detect network congestion
- Identify connection issues
- Monitor bandwidth utilization

#### System Statistics
- CPU info and topology
- Memory capacity and usage
- Uptime and load average
- System limits (ulimits)
- DMI information
- Thermal data

#### Summary Report
HTML-formatted summary with key metrics and comparisons.

---

## Development Profiling

The **setup-profiling.sh** script configures profiling tools for different languages and frameworks.

### Setup

```bash
setup-profiling.sh
```

This creates `~/.fedora-pop/profiling/` with language-specific helpers.

### Python Profiling

#### CPU Profiling with cProfile

```bash
python -m cProfile -s cumulative script.py
```

#### Using py-spy

```bash
# Profile running process
py-spy top --pid <PID>

# Record to flamegraph
py-spy record --pid <PID> -o profile.svg
```

#### Memory Profiling

```bash
python -m memory_profiler script.py

# Line-by-line analysis
kernprof -l -v script.py
```

### Go Profiling

Go has built-in pprof support:

```go
import _ "net/http/pprof"

// In main():
go func() {
    log.Println(http.ListenAndServe("localhost:6060", nil))
}()
```

**Analysis Commands:**
```bash
# CPU profile
go tool pprof http://localhost:6060/debug/pprof/profile?seconds=30

# Memory profile
go tool pprof http://localhost:6060/debug/pprof/heap

# Goroutine analysis
go tool pprof http://localhost:6060/debug/pprof/goroutine
```

### Rust Profiling

Using flamegraph:

```bash
cargo install flamegraph
cargo flamegraph

# View flamegraph.svg
```

### Node.js Profiling

#### Built-in CPU Profiling

```bash
node --prof app.js
node --prof-process isolate-*.log > profile.txt
```

#### Using Clinic.js

```bash
npm install -g clinic
clinic doctor -- node app.js
clinic flame -- node app.js
```

### Database Profiling

#### PostgreSQL

```bash
# Connect to database
psql -d database_name

# Run analysis queries
\i ~/.fedora-pop/profiling/database/postgres_profile.sql

# Enable detailed logging
ALTER SYSTEM SET log_statement = 'all';
SELECT pg_reload_conf();
```

#### MySQL

```bash
mysql -u user -p database_name < ~/.fedora-pop/profiling/database/mysql_profile.sql
```

---

## Web Dashboard

The **web-dashboard.sh** provides a real-time web UI for monitoring system metrics.

### Launch

```bash
# Default: port 8000
web-dashboard.sh

# Custom port
web-dashboard.sh --port 8080

# Debug mode
web-dashboard.sh --debug
```

### Access

Open browser to: `http://localhost:8000`

### Features

- **Real-time metrics**: CPU, memory, disk, network
- **Historical graphs**: 1-hour data with 5-second resolution
- **Responsive design**: Mobile-friendly layout
- **Export**: Download metrics as JSON
- **Prometheus-ready**: Export to external systems

### Metric Cards

Each metric shows:
- Current value
- Percentage bar (color-coded)
- Real-time graph

**Color Coding:**
- Green: 0-70%
- Yellow: 70-85%
- Red: 85%+

### API Endpoints

```bash
# Current metrics snapshot
curl http://localhost:8000/api/metrics

# Historical data (last 1 hour)
curl http://localhost:8000/api/history

# Export metrics as JSON
curl http://localhost:8000/api/export > metrics.json
```

---

## Logging & Metrics

### Journald Configuration

Located at: `/etc/journald.d/fedora-pop-performance.conf`

**Features:**
- Structured logging
- Persistent storage
- System accounting (CPU, memory, I/O)
- Compression and rotation
- 4-week retention

### Query Journald

```bash
# Show all logs since boot
journalctl -b

# High CPU events
journalctl -t kernel | grep -i cpu

# Thermal alerts
journalctl | grep -i thermal

# Memory events
journalctl | grep -i memory

# Real-time follow
journalctl -f

# Export to JSON
journalctl -o json > logs.json
```

### Rsyslog Configuration

Located at: `/etc/rsyslog.d/70-fedora-pop-performance.conf`

**Alert Categories:**
- Thermal events: `/var/log/thermal-alerts.log`
- CPU frequency: `/var/log/cpufreq.log`
- Memory alerts: `/var/log/memory-alerts.log`
- Disk errors: `/var/log/disk-errors.log`
- Network events: `/var/log/network-events.log`

### Prometheus (Optional)

Configuration at: `/etc/prometheus/fedora-pop-os-remix.yml`

**Export metrics:**
```bash
# Install node_exporter
dnf install node_exporter

# Start Prometheus
prometheus --config.file=/etc/prometheus/fedora-pop-os-remix.yml

# Access at: http://localhost:9090
```

---

## Baseline Interpretation

### CPU Baselines

**Healthy CPU Profile:**
- Average <50% at idle
- Short spikes OK (up to 95%)
- Sustained >80% indicates load
- Per-core imbalance suggests thread contention

**Red Flags:**
- Constant 90%+ usage
- Thermal throttling
- Load average > CPU count

### Memory Baselines

**Healthy Memory Profile:**
- <60% used for typical workload
- <5% swap usage
- No OOM (Out of Memory) messages
- Growing memory = potential leak

**Red Flags:**
- Constant 85%+
- Heavy swap usage
- Frequent OOM kills
- Large sudden increases

### Disk Baselines

**Healthy Disk Profile:**
- I/O <100 MB/s typical
- <80% capacity
- Consistent read/write patterns
- Few error messages

**Red Flags:**
- Sustained >200 MB/s unusual
- Capacity >90%
- I/O wait > 10%
- Disk errors in logs

### Network Baselines

**Healthy Network Profile:**
- <30% link utilization
- Low packet loss (<0.1%)
- Jitter <50ms
- Low error rate

**Red Flags:**
- Sustained >80% utilization
- Packet loss >1%
- High jitter variability
- Growing error counters

### Thermal Baselines

**Healthy Thermal Profile:**
- Idle: 30-50°C
- Load: 50-80°C
- Max: <90°C
- Minimal throttling

**Red Flags:**
- Idle >60°C
- Sustained >85°C
- Frequent throttling
- Fan running constantly

---

## Optimization Recommendations

### CPU Optimization

1. **Identify hot applications:**
   ```bash
   profile-system.sh
   # Review CPU profile for top functions
   ```

2. **Check CPU scaling:**
   ```bash
   cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor
   # Should be powersave (mobile) or schedutil (default)
   ```

3. **Enable turbo boost (if disabled):**
   ```bash
   echo 0 | sudo tee /sys/devices/system/cpu/intel_pstate/no_turbo
   ```

4. **Thread affinity:**
   - Pin CPU-intensive tasks to specific cores
   - Use `taskset` command

### Memory Optimization

1. **Find memory leaks:**
   ```bash
   valgrind --leak-check=full ./application
   ```

2. **Optimize heap:**
   ```bash
   python -m memory_profiler script.py
   ```

3. **Enable swap compression:**
   ```bash
   dnf install zswap
   # Enable in GRUB: zswap.enabled=1
   ```

4. **Tune kernel memory:**
   ```bash
   sysctl vm.swappiness=10  # Favor RAM
   sysctl vm.dirty_ratio=10 # Faster flushes
   ```

### Disk Optimization

1. **Enable disk caching:**
   ```bash
   fstrim -v /
   ```

2. **Optimize filesystem:**
   ```bash
   # Disable access time logging
   mount -o remount,noatime /
   ```

3. **Background I/O throttling:**
   ```bash
   echo idle | sudo tee /sys/block/sda/queue/scheduler
   ```

4. **Database tuning:**
   - PostgreSQL: Tune shared_buffers, work_mem
   - MySQL: Tune innodb_buffer_pool_size

### Network Optimization

1. **Enable TCP tuning:**
   ```bash
   sysctl -w net.ipv4.tcp_rmem="4096 87380 134217728"
   sysctl -w net.ipv4.tcp_wmem="4096 65536 134217728"
   ```

2. **Network interface optimization:**
   ```bash
   ethtool -C eth0 rx-usecs 0  # Reduce latency
   ```

3. **DNS caching:**
   ```bash
   dnf install dnsmasq
   systemctl enable dnsmasq
   ```

### Thermal Optimization

1. **Clean dust filters**
   - Regular maintenance prevents throttling

2. **Improve airflow:**
   - Ensure case vents are clear
   - Use quality thermal paste

3. **Monitor with:**
   ```bash
   watch -n1 'sensors'
   ```

4. **Emergency throttle settings:**
   ```bash
   echo 85 | sudo tee /sys/class/thermal/cooling_device0/cur_state
   ```

---

## Troubleshooting

### High CPU Usage

**Investigation:**
```bash
# 1. Identify hot process
fedora-pop-monitor  # View top processes
# or
ps aux --sort=-%cpu | head -10

# 2. Profile the process
py-spy record --pid <PID> -o profile.svg

# 3. Check if necessary
kill -9 <PID>  # If confirmed malicious
```

**Solutions:**
- Update application
- Check background services
- Disable unnecessary startup items
- Review cron jobs

### Memory Leaks

**Investigation:**
```bash
# Check growing memory
ps aux | grep -i app
# Check swap usage
free -h

# Profile memory
python -m memory_profiler script.py
```

**Solutions:**
- Application update
- Restart service periodically
- Increase available RAM
- Use memory limit: `ulimit -v <KB>`

### Disk I/O Bottleneck

**Investigation:**
```bash
# Check I/O wait
iostat -x 1 10

# Find heavy I/O processes
iotop -o

# Check disk errors
dmesg | grep -i error
```

**Solutions:**
- Upgrade to SSD
- Enable write-back caching
- Optimize database queries
- Reduce log verbosity

### Network Issues

**Investigation:**
```bash
# Check bandwidth
nethogs

# Analyze traffic
tcpdump -i eth0 -n 'tcp port 80'

# Check DNS
nslookup google.com
```

**Solutions:**
- Check network cable/WiFi signal
- Restart network interface
- Update network drivers
- Check firewall rules

### Thermal Throttling

**Investigation:**
```bash
# Monitor temperature
watch -n1 'sensors'

# Check throttling
cat /proc/cpuinfo | grep MHz
```

**Solutions:**
- Clean cooling system
- Reapply thermal paste
- Improve case airflow
- Use performance profile (if temperature acceptable)

### Slow System

**Comprehensive Check:**
```bash
# 1. System profile
profile-system.sh /tmp/profile 30

# 2. Check all metrics
fedora-pop-monitor

# 3. Web dashboard
web-dashboard.sh

# 4. Review reports
cat /tmp/profile/report_*/SUMMARY.txt
```

---

## CI/CD Integration

### Baseline Establishment

Add to your build pipeline:

```yaml
# GitHub Actions example
- name: Establish Performance Baseline
  run: |
    # Run profiling
    profile-system.sh ./baseline_profile 60
    
    # Archive results
    - uses: actions/upload-artifact@v2
      with:
        name: performance-baseline
        path: baseline_profile/
```

### Performance Regression Detection

```bash
#!/bin/bash
# Compare against baseline

CURRENT_PROFILE=$(profile-system.sh ./current 30)
BASELINE_PROFILE=$(cat .github/baseline.json)

# Compare metrics
if grep -q "high cpu" "$CURRENT_PROFILE"; then
    echo "PERFORMANCE REGRESSION: High CPU usage detected"
    exit 1
fi
```

---

## Additional Resources

- **Fedora Performance Tuning**: https://access.redhat.com/documentation/
- **Linux perf**: https://perf.wiki.kernel.org/
- **Prometheus**: https://prometheus.io/docs/
- **flamegraph**: http://www.brendangregg.com/flamegraphs.html

---

## Support and Contributions

For issues or improvements:
1. Check existing documentation
2. Review monitoring logs
3. Report with performance profile attached
4. Contribute improvements via pull request

---

**Last Updated**: 2024
**Version**: 1.0
**Maintainer**: Fedora Pop!_OSRemix Project
