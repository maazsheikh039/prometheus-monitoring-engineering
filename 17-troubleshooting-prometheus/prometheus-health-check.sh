#!/bin/bash

echo "=== Prometheus Health Check ==="
echo "Date: $(date)"
echo

echo "1. Checking Prometheus service status:"
systemctl is-active prometheus
echo

echo "2. Checking if Prometheus port 9090 is listening:"
ss -tlnp | grep -E ":9090\b" || echo "Port 9090 not listening"
echo

echo "3. Checking Prometheus API health:"
curl -s http://localhost:9090/-/healthy || echo "API health check failed"
echo

echo "4. Checking configuration validity:"
promtool check config /etc/prometheus/prometheus.yml
echo

echo "5. Checking targets status:"
curl -s http://localhost:9090/api/v1/targets | python3 -m json.tool 2>/dev/null || echo "Failed to get targets status"
echo

echo "6. Recent error logs:"
journalctl -u prometheus --since "5 minutes ago" --no-pager | grep -i error || echo "No recent errors found"
