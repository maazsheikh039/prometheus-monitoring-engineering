#!/bin/bash

echo "=== Testing Retention Policy Effectiveness ==="

generate_intensive_data() {
echo "Generating intensive data to test retention..."

for i in {1..5}; do
    tee ~/metrics_generator_$i.py > /dev/null <<EOL
#!/usr/bin/env python3
import http.server
import socketserver
import random

class MetricsHandler(http.server.BaseHTTPRequestHandler):
def do_GET(self):
    if self.path == '/metrics':
        self.send_response(200)
        self.send_header('Content-type', 'text/plain')
        self.end_headers()

        metrics = ""
        for j in range(100):
            value = random.uniform(0, 100)
            metrics += f"test_metric_{j}_generator_{i} {value}\n"

        self.wfile.write(metrics.encode())
    else:
        self.send_response(404)
        self.end_headers()

PORT = 808$i
socketserver.TCPServer.allow_reuse_address = True
try:
with socketserver.TCPServer(("", PORT), MetricsHandler) as httpd:
    print(f"Generator $i serving on port {PORT}")
    httpd.serve_forever()
except Exception as e:
print(f"Error starting generator $i: {e}")
EOL

    chmod +x ~/metrics_generator_$i.py
    python3 ~/metrics_generator_$i.py &
    echo "Started generator $i with PID $!"
done
}

update_prometheus_config() {
echo "Updating Prometheus configuration for intensive data collection..."

sudo tee /etc/prometheus/prometheus.yml > /dev/null <<EOF
global:
scrape_interval: 1s
evaluation_interval: 5s

scrape_configs:
- job_name: 'prometheus'
static_configs:
  - targets: ['localhost:9090']

- job_name: 'node_exporter'
static_configs:
  - targets: ['localhost:9100']
scrape_interval: 1s

- job_name: 'custom_metrics'
static_configs:
  - targets: ['localhost:8080']
scrape_interval: 1s

- job_name: 'intensive_metrics'
static_configs:
  - targets: ['localhost:8081', 'localhost:8082', 'localhost:8083', 'localhost:8084', 'localhost:8085']
scrape_interval: 1s
