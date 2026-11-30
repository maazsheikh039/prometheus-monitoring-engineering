#!/bin/bash

echo "=== Connectivity Monitoring Report ==="
echo "Timestamp: $(date)"
echo ""

# Check HTTP endpoints
echo "HTTP Endpoint Status:"
targets=("http://google.com" "http://github.com" "http://localhost:9090")

for target in "${targets[@]}"; do
status=$(curl -s "http://localhost:9090/api/v1/query?query=probe_success{instance=\"$target\"}" | \
python3 -c "import sys, json; data=json.load(sys.stdin); print(data['data']['result'][0]['value'][1] if data['data']['result'] else '0')" 2>/dev/null)

if [ "$status" = "1" ]; then
    echo "$target: UP"
else
    echo "$target: DOWN"
fi
done

echo ""
echo "TCP Port Status:"
tcp_targets=("localhost:3306" "localhost:9090")

for target in "${tcp_targets[@]}"; do
status=$(curl -s "http://localhost:9090/api/v1/query?query=probe_success{instance=\"$target\",job=\"blackbox_tcp\"}" | \
python3 -c "import sys, json; data=json.load(sys.stdin); print(data['data']['result'][0]['value'][1] if data['data']['result'] else '0')" 2>/dev/null)

if [ "$status" = "1" ]; then
    echo "$target: OPEN"
else
    echo "$target: CLOSED"
fi
done

echo ""
echo "=== End Connectivity Report ==="
