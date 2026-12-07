#!/usr/bin/env python3
"""
Fedora Pop!_OSRemix Web Dashboard
Real-time system metrics and performance visualization
"""

import os
import sys
import json
import time
import psutil
import threading
from datetime import datetime
from pathlib import Path
from collections import deque
from typing import Dict, List, Any

try:
    from flask import Flask, render_template_string, jsonify, send_file
    from flask_cors import CORS
except ImportError:
    print("Error: Flask not installed. Install with: pip install flask flask-cors")
    sys.exit(1)

class MetricsCollector:
    """Collect system metrics"""
    
    def __init__(self, max_history: int = 3600):
        self.max_history = max_history
        self.cpu_history = deque(maxlen=max_history)
        self.ram_history = deque(maxlen=max_history)
        self.disk_read_history = deque(maxlen=max_history)
        self.disk_write_history = deque(maxlen=max_history)
        self.net_recv_history = deque(maxlen=max_history)
        self.net_sent_history = deque(maxlen=max_history)
        self.timestamps = deque(maxlen=max_history)
        self.last_net_io = psutil.net_io_counters()
        self.last_disk_io = psutil.disk_io_counters()
        self.last_time = time.time()
    
    def collect(self):
        """Collect current metrics"""
        current_time = time.time()
        time_delta = current_time - self.last_time
        self.last_time = current_time
        
        # CPU
        self.cpu_history.append(psutil.cpu_percent(interval=0.1))
        
        # Memory
        mem = psutil.virtual_memory()
        self.ram_history.append(mem.percent)
        
        # Disk I/O
        try:
            disk_io = psutil.disk_io_counters()
            if time_delta > 0:
                read_rate = (disk_io.read_bytes - self.last_disk_io.read_bytes) / time_delta / 1024 / 1024
                write_rate = (disk_io.write_bytes - self.last_disk_io.write_bytes) / time_delta / 1024 / 1024
                self.disk_read_history.append(read_rate)
                self.disk_write_history.append(write_rate)
            self.last_disk_io = disk_io
        except:
            self.disk_read_history.append(0)
            self.disk_write_history.append(0)
        
        # Network I/O
        try:
            net_io = psutil.net_io_counters()
            if time_delta > 0:
                recv_rate = (net_io.bytes_recv - self.last_net_io.bytes_recv) / time_delta / 1024 / 1024
                sent_rate = (net_io.bytes_sent - self.last_net_io.bytes_sent) / time_delta / 1024 / 1024
                self.net_recv_history.append(recv_rate)
                self.net_sent_history.append(sent_rate)
            self.last_net_io = net_io
        except:
            self.net_recv_history.append(0)
            self.net_sent_history.append(0)
        
        # Timestamp
        self.timestamps.append(datetime.now().isoformat())
    
    def get_current_metrics(self) -> Dict[str, Any]:
        """Get current metrics snapshot"""
        mem = psutil.virtual_memory()
        disk = psutil.disk_usage('/')
        
        return {
            'timestamp': datetime.now().isoformat(),
            'cpu': {
                'percent': self.cpu_history[-1] if self.cpu_history else 0,
                'count': psutil.cpu_count()
            },
            'memory': {
                'percent': self.ram_history[-1] if self.ram_history else 0,
                'used_mb': mem.used / 1024 / 1024,
                'total_mb': mem.total / 1024 / 1024
            },
            'disk': {
                'percent': disk.percent,
                'used_gb': disk.used / 1024 / 1024 / 1024,
                'total_gb': disk.total / 1024 / 1024 / 1024
            },
            'network': {
                'recv_mbs': self.net_recv_history[-1] if self.net_recv_history else 0,
                'sent_mbs': self.net_sent_history[-1] if self.net_sent_history else 0
            }
        }
    
    def get_history(self) -> Dict[str, Any]:
        """Get historical data"""
        return {
            'timestamps': list(self.timestamps),
            'cpu': list(self.cpu_history),
            'ram': list(self.ram_history),
            'disk_read': list(self.disk_read_history),
            'disk_write': list(self.disk_write_history),
            'net_recv': list(self.net_recv_history),
            'net_sent': list(self.net_sent_history)
        }


# Create Flask app
app = Flask(__name__)
CORS(app)
collector = MetricsCollector()

# Start collection thread
def collection_loop():
    while True:
        collector.collect()
        time.sleep(1)

collection_thread = threading.Thread(target=collection_loop, daemon=True)
collection_thread.start()

# HTML Template
DASHBOARD_HTML = """
<!DOCTYPE html>
<html>
<head>
    <title>Fedora Pop!_OSRemix System Dashboard</title>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <script src="https://cdn.plot.ly/plotly-latest.min.js"></script>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            color: #333;
            min-height: 100vh;
            padding: 20px;
        }
        
        .container {
            max-width: 1400px;
            margin: 0 auto;
        }
        
        .header {
            background: white;
            border-radius: 10px;
            padding: 20px;
            margin-bottom: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .header h1 {
            color: #2a5298;
            margin-bottom: 10px;
        }
        
        .header .timestamp {
            color: #666;
            font-size: 14px;
        }
        
        .metrics-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 20px;
        }
        
        .metric-card {
            background: white;
            border-radius: 10px;
            padding: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            text-align: center;
        }
        
        .metric-label {
            color: #666;
            font-size: 12px;
            text-transform: uppercase;
            margin-bottom: 10px;
            letter-spacing: 1px;
        }
        
        .metric-value {
            font-size: 32px;
            font-weight: bold;
            color: #2a5298;
            margin-bottom: 5px;
        }
        
        .metric-unit {
            font-size: 14px;
            color: #999;
        }
        
        .metric-bar {
            width: 100%;
            height: 8px;
            background: #eee;
            border-radius: 4px;
            margin-top: 10px;
            overflow: hidden;
        }
        
        .metric-bar-fill {
            height: 100%;
            background: linear-gradient(90deg, #4CAF50, #FFC107);
            border-radius: 4px;
            transition: width 0.3s ease;
        }
        
        .metric-bar-fill.high {
            background: linear-gradient(90deg, #FF9800, #F44336);
        }
        
        .charts-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
            gap: 20px;
            margin-bottom: 20px;
        }
        
        .chart-card {
            background: white;
            border-radius: 10px;
            padding: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .chart-title {
            color: #333;
            font-weight: bold;
            margin-bottom: 15px;
            padding-bottom: 10px;
            border-bottom: 2px solid #2a5298;
        }
        
        .chart {
            width: 100%;
            height: 300px;
        }
        
        .footer {
            background: white;
            border-radius: 10px;
            padding: 20px;
            text-align: center;
            color: #666;
            font-size: 12px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .status-good {
            color: #4CAF50;
        }
        
        .status-warning {
            color: #FFC107;
        }
        
        .status-critical {
            color: #F44336;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🖥️ Fedora Pop!_OSRemix System Dashboard</h1>
            <div class="timestamp" id="timestamp">Last updated: --:--:--</div>
        </div>
        
        <div class="metrics-grid">
            <div class="metric-card">
                <div class="metric-label">CPU Usage</div>
                <div class="metric-value" id="cpu-value">--</div>
                <div class="metric-unit">%</div>
                <div class="metric-bar">
                    <div class="metric-bar-fill" id="cpu-bar" style="width: 0%"></div>
                </div>
            </div>
            
            <div class="metric-card">
                <div class="metric-label">Memory Usage</div>
                <div class="metric-value" id="memory-value">--</div>
                <div class="metric-unit">%</div>
                <div class="metric-bar">
                    <div class="metric-bar-fill" id="memory-bar" style="width: 0%"></div>
                </div>
            </div>
            
            <div class="metric-card">
                <div class="metric-label">Disk Usage</div>
                <div class="metric-value" id="disk-value">--</div>
                <div class="metric-unit">%</div>
                <div class="metric-bar">
                    <div class="metric-bar-fill" id="disk-bar" style="width: 0%"></div>
                </div>
            </div>
            
            <div class="metric-card">
                <div class="metric-label">Network (↓↑)</div>
                <div class="metric-value" id="network-value">--</div>
                <div class="metric-unit">MB/s</div>
            </div>
        </div>
        
        <div class="charts-container">
            <div class="chart-card">
                <div class="chart-title">CPU Usage</div>
                <div class="chart" id="cpu-chart"></div>
            </div>
            
            <div class="chart-card">
                <div class="chart-title">Memory Usage</div>
                <div class="chart" id="memory-chart"></div>
            </div>
            
            <div class="chart-card">
                <div class="chart-title">Disk I/O</div>
                <div class="chart" id="disk-chart"></div>
            </div>
            
            <div class="chart-card">
                <div class="chart-title">Network I/O</div>
                <div class="chart" id="network-chart"></div>
            </div>
        </div>
        
        <div class="footer">
            <p>Auto-refreshing every second | Fedora Pop!_OSRemix Performance Monitor</p>
        </div>
    </div>
    
    <script>
        async function updateMetrics() {
            try {
                const response = await fetch('/api/metrics');
                const data = await response.json();
                
                // Update timestamp
                document.getElementById('timestamp').textContent = 
                    'Last updated: ' + new Date(data.timestamp).toLocaleTimeString();
                
                // Update metric cards
                const cpuValue = Math.round(data.cpu.percent);
                document.getElementById('cpu-value').textContent = cpuValue;
                document.getElementById('cpu-bar').style.width = cpuValue + '%';
                document.getElementById('cpu-bar').className = 
                    'metric-bar-fill' + (cpuValue > 80 ? ' high' : '');
                
                const memValue = Math.round(data.memory.percent);
                document.getElementById('memory-value').textContent = memValue;
                document.getElementById('memory-bar').style.width = memValue + '%';
                document.getElementById('memory-bar').className = 
                    'metric-bar-fill' + (memValue > 80 ? ' high' : '');
                
                const diskValue = Math.round(data.disk.percent);
                document.getElementById('disk-value').textContent = diskValue;
                document.getElementById('disk-bar').style.width = diskValue + '%';
                document.getElementById('disk-bar').className = 
                    'metric-bar-fill' + (diskValue > 90 ? ' high' : '');
                
                const netValue = (data.network.recv_mbs + data.network.sent_mbs).toFixed(1);
                document.getElementById('network-value').textContent = netValue;
            } catch (error) {
                console.error('Error updating metrics:', error);
            }
        }
        
        async function updateCharts() {
            try {
                const response = await fetch('/api/history');
                const data = await response.json();
                
                // CPU Chart
                Plotly.react('cpu-chart', [{
                    y: data.cpu,
                    type: 'scatter',
                    mode: 'lines',
                    fill: 'tozeroy',
                    line: {color: '#2a5298'}
                }], {
                    title: '', margin: {t: 0, l: 40, r: 20, b: 30},
                    yaxis: {range: [0, 100]}, xaxis: {showticklabels: false}
                });
                
                // Memory Chart
                Plotly.react('memory-chart', [{
                    y: data.ram,
                    type: 'scatter',
                    mode: 'lines',
                    fill: 'tozeroy',
                    line: {color: '#FF9800'}
                }], {
                    title: '', margin: {t: 0, l: 40, r: 20, b: 30},
                    yaxis: {range: [0, 100]}, xaxis: {showticklabels: false}
                });
                
                // Disk I/O Chart
                Plotly.react('disk-chart', [
                    {y: data.disk_read, name: 'Read (MB/s)', line: {color: '#4CAF50'}},
                    {y: data.disk_write, name: 'Write (MB/s)', line: {color: '#F44336'}}
                ], {
                    title: '', margin: {t: 0, l: 40, r: 20, b: 30},
                    xaxis: {showticklabels: false}
                });
                
                // Network I/O Chart
                Plotly.react('network-chart', [
                    {y: data.net_recv, name: 'Recv (MB/s)', line: {color: '#2196F3'}},
                    {y: data.net_sent, name: 'Sent (MB/s)', line: {color: '#9C27B0'}}
                ], {
                    title: '', margin: {t: 0, l: 40, r: 20, b: 30},
                    xaxis: {showticklabels: false}
                });
            } catch (error) {
                console.error('Error updating charts:', error);
            }
        }
        
        // Initial update
        updateMetrics();
        updateCharts();
        
        // Refresh every second
        setInterval(updateMetrics, 1000);
        setInterval(updateCharts, 5000);
    </script>
</body>
</html>
"""

@app.route('/')
def index():
    return render_template_string(DASHBOARD_HTML)

@app.route('/api/metrics', methods=['GET'])
def get_metrics():
    return jsonify(collector.get_current_metrics())

@app.route('/api/history', methods=['GET'])
def get_history():
    return jsonify(collector.get_history())

@app.route('/api/export', methods=['GET'])
def export_data():
    """Export metrics as JSON"""
    data = {
        'current': collector.get_current_metrics(),
        'history': collector.get_history()
    }
    
    filepath = Path.home() / '.fedora-pop' / 'dashboard_export.json'
    filepath.parent.mkdir(parents=True, exist_ok=True)
    
    with open(filepath, 'w') as f:
        json.dump(data, f, indent=2, default=str)
    
    return send_file(filepath, as_attachment=True, download_name='dashboard_export.json')

def main():
    import argparse
    
    parser = argparse.ArgumentParser(description='Fedora Pop!_OSRemix Web Dashboard')
    parser.add_argument('--host', default='0.0.0.0', help='Server host')
    parser.add_argument('--port', type=int, default=8000, help='Server port')
    parser.add_argument('--debug', action='store_true', help='Enable debug mode')
    
    args = parser.parse_args()
    
    print(f"""
╔═══════════════════════════════════════════════════╗
║   Fedora Pop!_OSRemix Web Dashboard              ║
╚═══════════════════════════════════════════════════╝

Dashboard URL: http://localhost:{args.port}
Press Ctrl+C to stop
    """)
    
    try:
        app.run(host=args.host, port=args.port, debug=args.debug)
    except KeyboardInterrupt:
        print("\nServer stopped")

if __name__ == '__main__':
    main()
