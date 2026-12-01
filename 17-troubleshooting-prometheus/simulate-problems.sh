#!/bin/bash

echo "Simulating common Prometheus problems..."

echo "1. Testing configuration file permission issues:"
sudo chmod 600 /etc/prometheus/prometheus.yml
sudo systemctl restart prometheus || true
sleep 3
sudo systemctl status prometheus --no-pager -l | head -n 5 || true
echo "Fix: Restore proper permissions"
sudo chmod 644 /etc/prometheus/prometheus.yml
sudo chown prometheus:prometheus /etc/prometheus/prometheus.yml
sudo systemctl restart prometheus
sleep 3
echo

echo "2. Testing port conflict check on :9090:"
ss -tlnp | grep -E ":9090\b" || true
echo

echo "3. Testing invalid configuration:"
sudo cp /etc/prometheus/broken-syntax.yml /etc/prometheus/prometheus.yml
promtool check config /etc/prometheus/prometheus.yml || true
echo "Fix: Restore valid configuration"
sudo cp /etc/prometheus/prometheus-fixed.yml /etc/prometheus/prometheus.yml
sudo chown prometheus:prometheus /etc/prometheus/prometheus.yml
promtool check config /etc/prometheus/prometheus.yml
curl -fsS -X POST http://localhost:9090/-/reload >/dev/null 2>&1 || true
