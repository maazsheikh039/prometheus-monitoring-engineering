#!/bin/bash

LOG_FILE="/tmp/prometheus-diagnostics-$(date +%Y%m%d-%H%M%S).log"

echo "Prometheus Comprehensive Diagnostics" | tee "$LOG_FILE"
echo "=====================================" | tee -a "$LOG_FILE"
echo "Timestamp: $(date)" | tee -a "$LOG_FILE"
echo "Hostname: $(hostname)" | tee -a "$LOG_FILE"
echo | tee -a "$LOG_FILE"

run_check() {
echo "--- $1 ---" | tee -a "$LOG_FILE"
eval "$2" 2>&1 | tee -a "$LOG_FILE"
echo | tee -a "$LOG_FILE"
}

run_check "System Information" "uname -a"
run_check "Memory Usage" "free -h"
run_check "Disk Usage" "df -h"
run_check "CPU Information" "lscpu | head -10"

run_check "Prometheus Service Status" "systemctl status prometheus --no-pager"
run_check "Prometheus Process" "ps aux | grep prometheus"
run_check "Network Listening Ports" "ss -tlnp | grep -E ':(9090|9100)\b'"

run_check "Configuration Validation" "promtool check config /etc/prometheus/prometheus.yml"
run_check "Configuration File Permissions" "ls -la /etc/prometheus/prometheus.yml"
run_check "Data Directory Permissions" "ls -la /var/lib/prometheus/"

run_check "Prometheus Health Check" "curl -s http://localhost:9090/-/healthy"
run_check "Prometheus Ready Check" "curl -s http://localhost:9090/-/ready"
run_check "Node Exporter Check" "curl -s http://localhost:9100/metrics | head -5"

run_check "Recent Prometheus Logs" "journalctl -u prometheus --since '10 minutes ago' --no-pager"

echo "Diagnostics complete. Full log saved to: $LOG_FILE" | tee -a "$LOG_FILE"
