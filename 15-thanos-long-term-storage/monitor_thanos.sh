#!/bin/bash

echo "=== Thanos Components Monitoring ==="
echo ""

echo "1. Memory Usage:"
ps aux | grep -E "(prometheus|thanos)" | grep -v grep | awk '{print $11 " - RSS: " $6/1024 " MB, VSZ: " $5/1024 " MB"}'

echo ""
echo "2. Disk Usage:"
echo "Prometheus data: $(du -sh /var/lib/prometheus/ 2>/dev/null | cut -f1)"
echo "Thanos store data: $(du -sh /var/lib/thanos/ 2>/dev/null | cut -f1)"
echo "MinIO data: $(du -sh ~/thanos-lab/storage/minio-data/ 2>/dev/null | cut -f1)"

echo ""
echo "3. Network Connections:"
ss -tlnp | grep -E ":(9090|10901|10902|10903|10904|10905|10906|10907)\b" | wc -l | xargs echo "Listening Thanos/Prometheus sockets:"

echo ""
echo "4. Object Storage Stats:"
mc ls local/thanos-bucket/ --recursive 2>/dev/null | wc -l | xargs echo "Objects in storage:"

echo ""
echo "5. Recent Errors (last 10 minutes):"
sudo journalctl --since "10 minutes ago" | grep -i error | grep -E "(prometheus|thanos)" | wc -l | xargs echo "Error count:"
