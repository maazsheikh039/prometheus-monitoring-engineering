#!/bin/bash

echo "=== MySQL Monitoring Report ==="
echo "Timestamp: $(date)"
echo ""

# MySQL Connection Status
echo "MySQL Connections:"
curl -s 'http://localhost:9090/api/v1/query?query=mysql_global_status_threads_connected' | \
python3 -c "import sys, json; data=json.load(sys.stdin); print(f'Active Connections: {data[\"data\"][\"result\"][0][\"value\"][1]}')" 2>/dev/null || echo "MySQL connection data not available"

# MySQL Uptime
echo "MySQL Uptime:"
curl -s 'http://localhost:9090/api/v1/query?query=mysql_global_status_uptime' | \
python3 -c "import sys, json; data=json.load(sys.stdin); uptime=int(float(data[\"data\"][\"result\"][0][\"value\"][1])); print(f'Uptime: {uptime//3600}h {(uptime%3600)//60}m {uptime%60}s')" 2>/dev/null || echo "MySQL uptime data not available"

echo ""
echo "=== End MySQL Report ==="
