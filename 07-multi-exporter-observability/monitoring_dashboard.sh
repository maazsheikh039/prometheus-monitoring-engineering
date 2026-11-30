#!/bin/bash

clear
echo "=========================================="
echo "    COMPREHENSIVE MONITORING DASHBOARD    "
echo "=========================================="
echo "Timestamp: $(date)"
echo ""

# System Metrics
echo "--- SYSTEM METRICS ---"
echo "CPU Usage:"
cpu_usage=$(curl -s 'http://localhost:9090/api/v1/query?query=100%20-%20(avg%20by%20(instance)%20(rate(node_cpu_seconds_total{mode="idle"}[5m]))%20*%20100)' | \
python3 -c "import sys, json; data=json.load(sys.stdin); print(f'{float(data[\"data\"][\"result\"][0][\"value\"][1]):.2f}%')" 2>/dev/null || echo "N/A")
echo "  Current: $cpu_usage"

echo "Memory Usage:"
mem_usage=$(curl -s 'http://localhost:9090/api/v1/query?query=(1%20-%20(node_memory_MemAvailable_bytes%20/%20node_memory_MemTotal_bytes))%20*%20100' | \
python3 -c "import sys, json; data=json.load(sys.stdin); print(f'{float(data[\"data\"][\"result\"][0][\"value\"][1]):.2f}%')" 2>/dev/null || echo "N/A")
echo "  Current: $mem_usage"

echo "Load Average:"
load_avg=$(curl -s 'http://localhost:9090/api/v1/query?query=node_load1' | \
python3 -c "import sys, json; data=json.load(sys.stdin); print(f'{float(data[\"data\"][\"result\"][0][\"value\"][1]):.2f}')" 2>/dev/null || echo "N/A")
echo "  1-minute: $load_avg"

echo ""

# Database Metrics
echo "--- DATABASE METRICS ---"
mysql_connections=$(curl -s 'http://localhost:9090/api/v1/query?query=mysql_global_status_threads_connected' | \
python3 -c "import sys, json; data=json.load(sys.stdin); print(data[\"data\"][\"result\"][0][\"value\"][1])" 2>/dev/null || echo "N/A")
echo "MySQL Connections: $mysql_connections"

mysql_queries=$(curl -s 'http://localhost:9090/api/v1/query?query=rate(mysql_global_status_queries[5m])' | \
python3 -c "import sys, json; data=json.load(sys.stdin); print(f'{float(data[\"data\"][\"result\"][0][\"value\"][1]):.2f}/sec')" 2>/dev/null || echo "N/A")
echo "MySQL Queries/sec: $mysql_queries"

echo ""

# Service Status
echo "--- SERVICE STATUS ---"
services=("prometheus" "node_exporter" "mysql_exporter" "blackbox_exporter" "mysql")

for service in "${services[@]}"; do
status=$(systemctl is-active "$service" 2>/dev/null)
if [ "$status" = "active" ]; then
    echo "$service: RUNNING"
else
    echo "$service: STOPPED"
fi
done

echo ""

# Connectivity Status
echo "--- CONNECTIVITY STATUS ---"
http_targets=("http://google.com" "http://github.com")

for target in "${http_targets[@]}"; do
status=$(curl -s "http://localhost:9090/api/v1/query?query=probe_success{instance=\"$target\"}" | \
python3 -c "import sys, json; data=json.load(sys.stdin); print(data['data']['result'][0]['value'][1] if data['data']['result'] else '0')" 2>/dev/null)

if [ "$status" = "1" ]; then
    echo "$target: REACHABLE"
else
    echo "$target: UNREACHABLE"
fi
done

echo ""
echo "=========================================="
echo "Dashboard refresh: ./monitoring_dashboard.sh"
echo "Prometheus Web UI: http://localhost:9090"
echo "=========================================="
