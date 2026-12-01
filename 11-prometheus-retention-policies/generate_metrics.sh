#!/bin/bash

echo "Starting metric generation for retention testing..."

tee ~/custom_metrics.py > /dev/null <<'EOL'
#!/usr/bin/env python3
import http.server
import socketserver
import time
import random

class MetricsHandler(http.server.BaseHTTPRequestHandler):
def do_GET(self):
    if self.path == '/metrics':
        self.send_response(200)
        self.send_header('Content-type', 'text/plain')
        self.end_headers()

        cpu_usage = random.uniform(10, 90)
        memory_usage = random.uniform(20, 80)
        disk_io = random.randint(100, 1000)
        network_bytes = random.randint(1000, 10000)

        metrics = f"""# HELP custom_cpu_usage CPU usage percentage
# TYPE custom_cpu_usage gauge
custom_cpu_usage {cpu_usage}

# HELP custom_memory_usage Memory usage percentage
# TYPE custom_memory_usage gauge
custom_memory_usage {memory_usage}

# HELP custom_disk_io Disk I/O operations
# TYPE custom_disk_io counter
custom_disk_io {disk_io}

# HELP custom_network_bytes Network bytes transferred
# TYPE custom_network_bytes counter
custom_network_bytes {network_bytes}

# HELP custom_request_duration Request duration in seconds
# TYPE custom_request_duration histogram
custom_request_duration_bucket{{le="0.1"}} {random.randint(10, 50)}
custom_request_duration_bucket{{le="0.5"}} {random.randint(50, 100)}
custom_request_duration_bucket{{le="1.0"}} {random.randint(100, 150)}
custom_request_duration_bucket{{le="+Inf"}} {random.randint(150, 200)}
custom_request_duration_sum {random.uniform(10, 100)}
custom_request_duration_count {random.randint(100, 500)}
"""
        self.wfile.write(metrics.encode())
    else:
        self.send_response(404)
        self.end_headers()

PORT = 8080
socketserver.TCPServer.allow_reuse_address = True
with socketserver.TCPServer(("", PORT), MetricsHandler) as httpd:
print(f"Serving metrics on port {PORT}")
httpd.serve_forever()
EOL

chmod +x ~/custom_metrics.py

echo "Starting custom metrics server on port 8080..."
python3 ~/custom_metrics.py &
METRICS_PID=$!

echo "Custom metrics server started with PID: $METRICS_PID"
echo "You can stop it later with: kill $METRICS_PID"
echo "Metrics available at: http://localhost:8080/metrics"
