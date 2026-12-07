#!/bin/bash
#
# Development Performance Profiling Setup
# Configure profiling tools for Python, Go, Rust, Node.js, and databases
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${HOME}/.fedora-pop/profiling"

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

setup_python_profiling() {
    log_info "Setting up Python profiling tools..."
    
    mkdir -p "$CONFIG_DIR/python"
    
    # Create profiling helper script
    cat > "$CONFIG_DIR/python/profile_app.py" << 'PYEOF'
#!/usr/bin/env python3
"""
Profiling wrapper for Python applications
Usage: python profile_app.py <script.py> <args...>
"""

import cProfile
import pstats
import sys
import io
from pathlib import Path

def profile_app(script, args):
    """Profile a Python application"""
    globals_dict = {'__name__': '__main__', '__file__': script}
    
    # Read the script
    with open(script) as f:
        code = f.read()
    
    # Compile it
    code = compile(code, script, 'exec')
    
    # Profile execution
    profiler = cProfile.Profile()
    profiler.enable()
    
    try:
        exec(code, globals_dict)
    except SystemExit:
        pass
    finally:
        profiler.disable()
    
    # Print stats
    s = io.StringIO()
    ps = pstats.Stats(profiler, stream=s).sort_stats('cumulative')
    ps.print_stats(20)
    
    print(s.getvalue())
    
    # Save to file
    report_file = Path(script).stem + "_profile.txt"
    with open(report_file, 'w') as f:
        ps = pstats.Stats(profiler, stream=f).sort_stats('cumulative')
        ps.print_stats()
    
    print(f"\nProfile saved to: {report_file}")

if __name__ == '__main__':
    if len(sys.argv) < 2:
        print("Usage: python profile_app.py <script.py> [args...]")
        sys.exit(1)
    
    script = sys.argv[1]
    sys.argv = sys.argv[1:]  # Remove profiler script name
    
    profile_app(script, sys.argv[2:])
PYEOF
    
    chmod +x "$CONFIG_DIR/python/profile_app.py"
    
    # Install Python profiling tools
    log_info "Installing Python profiling dependencies..."
    pip install --user --quiet py-spy memory-profiler line_profiler flamegraph 2>/dev/null || {
        log_info "Some Python tools may require manual installation"
    }
    
    # Create memory profiling helper
    cat > "$CONFIG_DIR/python/memory_profile.py" << 'PYEOF'
#!/usr/bin/env python3
"""Memory profiler wrapper"""
from memory_profiler import profile
import sys

# Decorate the main function
exec_globals = {}
with open(sys.argv[1]) as f:
    code = compile(f.read(), sys.argv[1], 'exec')
    exec(code, exec_globals)

if 'main' in exec_globals:
    exec_globals['main'] = profile(exec_globals['main'])
    exec_globals['main']()
PYEOF
    
    chmod +x "$CONFIG_DIR/python/memory_profile.py"
    
    log_success "Python profiling setup complete"
}

setup_go_profiling() {
    log_info "Setting up Go profiling tools..."
    
    mkdir -p "$CONFIG_DIR/go"
    
    # Create Go profiling helper
    cat > "$CONFIG_DIR/go/profile.sh" << 'GOEOF'
#!/bin/bash
# Go pprof profiling helper

BINARY="${1:?Usage: $0 <binary> [pprof_port]}"
PORT="${2:-6060}"

export PPROF_PORT=$PORT

log_info "Starting Go profiling..."
log_info "CPU Profile: go tool pprof http://localhost:$PORT/debug/pprof/profile"
log_info "Memory Profile: go tool pprof http://localhost:$PORT/debug/pprof/heap"
log_info "Goroutines: go tool pprof http://localhost:$PORT/debug/pprof/goroutine"
log_info "Trace: curl http://localhost:$PORT/debug/pprof/trace?seconds=5 > trace.out"

$BINARY &
APP_PID=$!

sleep 2

echo "Application PID: $APP_PID"
echo "Press Ctrl+C to stop"

wait $APP_PID
GOEOF
    
    chmod +x "$CONFIG_DIR/go/profile.sh"
    
    # Install Go tools
    if command -v go &> /dev/null; then
        log_info "Installing Go profiling tools..."
        go install github.com/google/pprof@latest 2>/dev/null || true
        go install github.com/flamegraph-rs/flamegraph@latest 2>/dev/null || true
    fi
    
    log_success "Go profiling setup complete"
}

setup_rust_profiling() {
    log_info "Setting up Rust profiling tools..."
    
    mkdir -p "$CONFIG_DIR/rust"
    
    # Create Rust profiling helper
    cat > "$CONFIG_DIR/rust/profile.sh" << 'RUSTEOF'
#!/bin/bash
# Rust profiling helper using flamegraph

BINARY="${1:?Usage: $0 <binary>}"

if ! command -v flamegraph &> /dev/null; then
    log_info "Installing flamegraph..."
    cargo install flamegraph
fi

log_info "Profiling Rust application: $BINARY"
cargo flamegraph --bin "$(basename "$BINARY")"

log_success "Flamegraph generated: flamegraph.svg"
RUSTEOF
    
    chmod +x "$CONFIG_DIR/rust/profile.sh"
    
    # Cargo profiling setup
    if command -v cargo &> /dev/null; then
        log_info "Installing Rust profiling tools..."
        cargo install flamegraph 2>/dev/null || true
    fi
    
    log_success "Rust profiling setup complete"
}

setup_nodejs_profiling() {
    log_info "Setting up Node.js profiling tools..."
    
    mkdir -p "$CONFIG_DIR/nodejs"
    
    # Create Node.js profiling helper
    cat > "$CONFIG_DIR/nodejs/profile.sh" << 'JSEOF'
#!/bin/bash
# Node.js profiling helper

APP="${1:?Usage: $0 <app.js> [duration]}"
DURATION="${2:-30}"

log_info "Starting Node.js profiling..."

# CPU profiling
node --prof "$APP" &
APP_PID=$!

sleep "$DURATION"
kill $APP_PID

# Process the profile
node --prof-process isolate-*.log > profile.txt

log_success "Profile saved to: profile.txt"
JSEOF
    
    chmod +x "$CONFIG_DIR/nodejs/profile.sh"
    
    # Install Node.js profiling tools
    if command -v npm &> /dev/null; then
        log_info "Installing Node.js profiling tools..."
        npm install -g clinic 2>/dev/null || true
        npm install -g autocannon 2>/dev/null || true
    fi
    
    log_success "Node.js profiling setup complete"
}

setup_database_profiling() {
    log_info "Setting up database profiling tools..."
    
    mkdir -p "$CONFIG_DIR/database"
    
    # PostgreSQL profiling
    cat > "$CONFIG_DIR/database/postgres_profile.sql" << 'SQLEOF'
-- PostgreSQL Performance Analysis

-- Table sizes
SELECT
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
FROM pg_tables
WHERE schemaname != 'pg_catalog'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- Index usage
SELECT
    schemaname,
    tablename,
    indexname,
    idx_scan,
    idx_tup_read,
    idx_tup_fetch
FROM pg_stat_user_indexes
ORDER BY idx_scan DESC;

-- Slow queries (requires pg_stat_statements)
SELECT
    query,
    calls,
    mean_time,
    max_time,
    total_time
FROM pg_stat_statements
ORDER BY mean_time DESC
LIMIT 20;

-- Cache hit ratio
SELECT
    sum(heap_blks_read) as heap_read,
    sum(heap_blks_hit) as heap_hit,
    sum(heap_blks_hit) / (sum(heap_blks_hit) + sum(heap_blks_read)) as ratio
FROM pg_statio_user_tables;
SQLEOF
    
    # MySQL profiling
    cat > "$CONFIG_DIR/database/mysql_profile.sql" << 'SQLEOF'
-- MySQL Performance Analysis

-- Table sizes
SELECT
    table_schema,
    table_name,
    ROUND(((data_length + index_length) / 1024 / 1024), 2) AS size_mb
FROM information_schema.tables
WHERE table_schema != 'information_schema'
ORDER BY (data_length + index_length) DESC;

-- Slow query log status
SHOW VARIABLES LIKE 'slow_query%';

-- Active processes
SHOW PROCESSLIST;

-- Table statistics
SHOW TABLE STATUS;

-- InnoDB status
SHOW ENGINE INNODB STATUS\G
SQLEOF
    
    # Install database tools
    log_info "Installing database profiling tools..."
    
    if command -v psql &> /dev/null; then
        log_info "pgBadger available for PostgreSQL analysis"
    fi
    
    if command -v mysql &> /dev/null; then
        log_info "MySQL analysis tools available"
    fi
    
    log_success "Database profiling setup complete"
}

setup_container_profiling() {
    log_info "Setting up container profiling tools..."
    
    mkdir -p "$CONFIG_DIR/container"
    
    # Docker stats monitoring
    cat > "$CONFIG_DIR/container/docker_stats.sh" << 'DOCKEREOF'
#!/bin/bash
# Monitor Docker container performance

CONTAINER="${1:?Usage: $0 <container_id>}"

docker stats --no-stream "$CONTAINER"
DOCKEREOF
    
    chmod +x "$CONFIG_DIR/container/docker_stats.sh"
    
    log_success "Container profiling setup complete"
}

create_profiling_guide() {
    log_info "Creating profiling guide..."
    
    cat > "$CONFIG_DIR/PROFILING_GUIDE.md" << 'GUIDEEOF'
# Development Performance Profiling Guide

## Python Profiling

### CPU Profiling
```bash
# Using cProfile
python -m cProfile -s cumulative script.py

# Using py-spy (for running processes)
py-spy top --pid <PID>
py-spy record --pid <PID> -o profile.svg
```

### Memory Profiling
```bash
# Using memory_profiler
pip install memory_profiler
python -m memory_profiler script.py

# Line-by-line analysis
kernprof -l -v script.py
```

## Go Profiling

### CPU Profiling
```bash
# Add to main.go
import _ "net/http/pprof"

# Profile
go tool pprof http://localhost:6060/debug/pprof/profile?seconds=30
```

### Flamegraph
```bash
cargo install flamegraph
flamegraph -o profile.svg -- ./binary
```

## Rust Profiling

### Using flamegraph
```bash
cargo install flamegraph
cargo flamegraph
```

### Using perf
```bash
perf record --call-graph=dwarf ./binary
perf report
```

## Node.js Profiling

### CPU Profiling
```bash
node --prof app.js
node --prof-process isolate-*.log > profile.txt
```

### Using clinic.js
```bash
npm install -g clinic
clinic doctor -- node app.js
clinic flame -- node app.js
```

## Database Profiling

### PostgreSQL
```bash
psql -d database -f postgres_profile.sql
```

### MySQL
```bash
mysql -u user -p database < mysql_profile.sql
```

## Container Profiling

### Docker
```bash
docker stats <container>
docker top <container>
docker exec <container> top
```

GUIDEEOF
    
    log_success "Profiling guide created"
}

main() {
    echo -e "${BLUE}"
    echo "╔═══════════════════════════════════════════════════╗"
    echo "║   Development Performance Profiling Setup        ║"
    echo "╚═══════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    mkdir -p "$CONFIG_DIR"
    
    setup_python_profiling
    setup_go_profiling
    setup_rust_profiling
    setup_nodejs_profiling
    setup_database_profiling
    setup_container_profiling
    create_profiling_guide
    
    echo ""
    log_success "Development profiling setup complete!"
    log_info "Configuration directory: $CONFIG_DIR"
    log_info "View guide: cat $CONFIG_DIR/PROFILING_GUIDE.md"
}

main "$@"
