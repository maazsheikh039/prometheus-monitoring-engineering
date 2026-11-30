#!/bin/bash

echo "=== System Monitoring Report ==="
echo "Timestamp: $(date)"
echo ""

# CPU Usage
echo "CPU Metrics:"
curl -s 'http://localhost:9090/api/v1/query?query=100%20-%20(avg%20by%20(instance)%20(rate(node_cpu_seconds_total{mode="idle"}[5m]))%20*%20100)' | \
python3 -c "import sys, json; data=json.load(sys.stdin); print(f'CPU Usage: {float(data[\"data\"][\"result\"][0][\"value\"][1]):.2f}%')" 2>/dev/null || echo "CPU data not available"

# Memory Usage
echo "Memory Metrics:"
curl -s 'http://localhost:9090/api/v1/query?query=(1%20-%20(node_memory_MemAvailable_bytes%20/%20node_memory_MemTotal_bytes))%20*%20100' | \
python3 -c "import sys, json; data=json.load(sys.stdin); print(f'Memory Usage: {float(data[\"data\"][\"result\"][0][\"value\"][1]):.2f}%')" 2>/dev/null || echo "Memory data not available"

echo ""
echo "=== End Report ==="
