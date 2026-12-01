#!/bin/bash

echo "=== Prometheus Retention Monitoring Script ==="
echo "Starting monitoring at $(date)"
echo

show_storage_info() {
echo "--- Storage Information ---"
echo "Prometheus data directory size:"
du -sh /var/lib/prometheus/
echo

echo "Detailed breakdown:"
du -h /var/lib/prometheus/* 2>/dev/null | head -10
echo

echo "Available disk space:"
df -h /var/lib/prometheus/
echo
}

show_retention_settings() {
echo "--- Current Retention Settings ---"
ps aux | grep prometheus | grep -v grep | grep -o '\--storage\.tsdb\.retention\.[^ ]*'
echo
}

show_tsdb_stats() {
echo "--- TSDB Statistics ---"
curl -s http://localhost:9090/api/v1/status/tsdb | jq '.data' 2>/dev/null || echo "Could not fetch TSDB stats"
echo
}

show_data_range() {
echo "--- Data Time Range ---"
oldest=$(curl -s "http://localhost:9090/api/v1/query?query=prometheus_tsdb_symbol_table_size_bytes" | jq -r '.data.result[0].value[0]' 2>/dev/null)
if [ "$oldest" != "null" ] && [ -n "$oldest" ]; then
    echo "Sample timestamp: $(date -d @${oldest%.*} 2>/dev/null || echo 'Invalid timestamp')"
fi
echo "Current time: $(date)"
echo
}

monitor_loop() {
local duration=${1:-300}
local interval=${2:-30}

echo "Monitoring for $duration seconds with $interval second intervals..."
echo "Press Ctrl+C to stop monitoring"
echo

local end_time=$(($(date +%s) + duration))

while [ $(date +%s) -lt $end_time ]; do
    echo "=== Monitoring Update: $(date) ==="
    show_storage_info
    show_retention_settings
    show_tsdb_stats
    show_data_range

    echo "--- Recent Log Entries ---"
    sudo journalctl -u prometheus --since "1 minute ago" --no-pager -n 5 2>/dev/null || echo "No recent log entries"
    echo

    echo "Sleeping for $interval seconds..."
    echo "=================================================="
    echo

    sleep $interval
done
}

if [ $# -eq 0 ]; then
echo "Usage: $0 [duration_seconds] [interval_seconds]"
echo "Example: $0 600 60  # Monitor for 10 minutes with 1-minute intervals"
echo
echo "Running with default settings (5 minutes, 30-second intervals)..."
echo
monitor_loop
else
monitor_loop $1 $2
fi
