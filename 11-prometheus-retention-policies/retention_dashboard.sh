#!/bin/bash

show_header() {
clear
echo "========================================================"
echo "           PROMETHEUS RETENTION DASHBOARD"
echo "========================================================"
echo "Last updated: $(date)"
echo
}

show_key_metrics() {
echo "--- KEY RETENTION METRICS ---"

local storage_size=$(du -sh /var/lib/prometheus/ 2>/dev/null | cut -f1)
echo "Total storage used: $storage_size"

local block_count=$(ls -1 /var/lib/prometheus/ 2>/dev/null | grep -E '^[0-9]' | wc -l)
echo "Number of data blocks: $block_count"

local oldest_block=$(ls -1t /var/lib/prometheus/ 2>/dev/null | grep -E '^[0-9]' | tail -1)
if [ -n "$oldest_block" ]; then
    local oldest_time=$(stat -c %Y "/var/lib/prometheus/$oldest_block" 2>/dev/null)
    if [ -n "$oldest_time" ]; then
        echo "Oldest data block: $(date -d @$oldest_time)"
    fi
fi

echo "Current retention settings:"
ps aux | grep prometheus | grep -v grep | grep -o '\--storage\.tsdb\.retention\.[^ ]*' | sed 's/^/  /'
echo
}

show_tsdb_health() {
echo "--- TSDB HEALTH ---"

local tsdb_stats=$(curl -s http://localhost:9090/api/v1/status/tsdb 2>/dev/null)
if [ $? -eq 0 ] && [ -n "$tsdb_stats" ]; then
    echo "TSDB Status: Healthy"
    echo "$tsdb_stats" | jq -r '.data.headStats | "Head samples: \(.numSeries) series, \(.numSamples) samples"' 2>/dev/null || echo "Could not parse head stats"
else
    echo "TSDB Status: Unable to connect"
fi
echo
}

show_recent_activity() {
echo "--- RECENT ACTIVITY ---"

echo "Recent Prometheus logs:"
sudo journalctl -u prometheus --since "5 minutes ago" --no-pager -n 3 2>/dev/null | tail -3 | sed 's/^/  /' || echo "  No recent logs available"
echo
}

show_disk_space() {
echo "--- DISK SPACE ---"
df -h /var/lib/prometheus/ | tail -1 | awk '{print "Used: " $3 " / " $2 " (" $5 " full)"}'
echo
}

show_recommendations() {
echo "--- RECOMMENDATIONS ---"

local storage_size_bytes=$(du -sb /var/lib/prometheus/ 2>/dev/null | cut -f1)
local storage_mb=$((storage_size_bytes / 1024 / 1024))

if [ $storage_mb -gt 500 ]; then
    echo "⚠ Storage usage is high ($storage_mb MB). Consider:"
    echo "  - Reducing retention time"
    echo "  - Increasing retention size limit"
    echo "  - Reducing scrape frequency"
elif [ $storage_mb -lt 50 ]; then
    echo "✓ Storage usage is optimal ($storage_mb MB)"
else
    echo "ℹ Storage usage is moderate ($storage_mb MB)"
fi
echo
}

run_dashboard() {
local refresh_interval=${1:-30}

echo "Starting retention dashboard (refresh every $refresh_interval seconds)"
echo "Press Ctrl+C to exit"
sleep 2

while true; do
    show_header
    show_key_metrics
    show_tsdb_health
    show_recent_activity
    show_disk_space
    show_recommendations

    echo "Next refresh in $refresh_interval seconds..."
    sleep $refresh_interval
done
}

if [ "$1" = "--once" ]; then
show_header
show_key_metrics
show_tsdb_health
show_recent_activity
show_disk_space
show_recommendations
else
run_dashboard ${1:-30}
fi
