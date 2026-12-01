#!/bin/bash

echo "=== Thanos Setup Verification ==="
echo ""

echo "1. Service Status:"
services=("prometheus" "node_exporter" "thanos-sidecar" "thanos-query" "thanos-store" "thanos-compactor")
for service in "${services[@]}"; do
    if systemctl is-active --quiet "$service"; then
        echo "   ✓ $service is running"
    else
        echo "   ✗ $service is not running"
    fi
done

echo ""
echo "2. Port Connectivity:"
ports=("9090:Prometheus" "9100:Node Exporter" "10902:Thanos Sidecar" "10904:Thanos Query" "10906:Thanos Store" "10907:Thanos Compactor" "9000:MinIO")
for port_desc in "${ports[@]}"; do
    port=$(echo "$port_desc" | cut -d: -f1)
    desc=$(echo "$port_desc" | cut -d: -f2)
    if nc -z localhost "$port" 2>/dev/null; then
        echo "   ✓ $desc (port $port) is accessible"
    else
        echo "   ✗ $desc (port $port) is not accessible"
    fi
done

echo ""
echo "3. Object Storage:"
bucket_contents=$(mc ls local/thanos-bucket/ --recursive 2>/dev/null | wc -l)
if [ "$bucket_contents" -gt 0 ]; then
    echo "   ✓ Object storage contains $bucket_contents items"
else
    echo "   ⚠ Object storage has 0 items yet (TSDB blocks upload once 2h blocks seal)"
fi

echo ""
echo "4. Thanos Query Stores:"
stores_response=$(curl -s "http://localhost:10904/api/v1/stores" 2>/dev/null)
if echo "$stores_response" | grep -q "sidecar"; then
    echo "   ✓ Thanos Query can see sidecar store"
else
    echo "   ✗ Thanos Query cannot see sidecar store"
fi

echo ""
echo "5. Sample Query Test:"
query_response=$(curl -s "http://localhost:10904/api/v1/query?query=up" 2>/dev/null)
if echo "$query_response" | grep -q '"status":"success"'; then
    echo "   ✓ Sample query executed successfully"
else
    echo "   ✗ Sample query failed"
fi

echo ""
echo "=== Verification Complete ==="
