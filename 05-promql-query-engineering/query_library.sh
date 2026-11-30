#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./pql.sh
source "${SCRIPT_DIR}/pql.sh"

# CPU dimension
CPU_UTIL='100 - (avg(rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)'
CPU_BY_MODE='sum by (mode) (rate(node_cpu_seconds_total[5m])) * 100'
CPU_EXCL_IDLE_IOWAIT='sum by (cpu) (rate(node_cpu_seconds_total{mode!~"idle|iowait"}[5m]))'

# Memory dimension
MEM_USED_PCT='(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100'
MEM_AVAILABLE_GB='node_memory_MemAvailable_bytes / 1073741824'
MEM_TREND='predict_linear(node_memory_MemAvailable_bytes[30m], 3600)'

# Disk dimension
DISK_USED_PCT='(1 - (node_filesystem_free_bytes{fstype!~"tmpfs|devtmpfs|overlay|squashfs"} / node_filesystem_size_bytes{fstype!~"tmpfs|devtmpfs|overlay|squashfs"})) * 100'
DISK_READ_RATE='sum(rate(node_disk_read_bytes_total[5m]))'
DISK_WRITE_RATE='sum(rate(node_disk_written_bytes_total[5m]))'
DISK_IO_UTIL='avg(rate(node_disk_io_time_seconds_total[5m])) * 100'

# Network dimension
NET_RX_RATE='sum(rate(node_network_receive_bytes_total{device!~"lo|docker.*|br-.*|veth.*"}[5m]))'
NET_TX_RATE='sum(rate(node_network_transmit_bytes_total{device!~"lo|docker.*|br-.*|veth.*"}[5m]))'
NET_ERR_RATE='sum(rate(node_network_receive_errs_total[5m])) + sum(rate(node_network_transmit_errs_total[5m]))'
NET_TOP3='topk(3, rate(node_network_receive_bytes_total[5m]))'

# Alerting threshold queries - these return an empty result set when the condition is not breached
ALERT_CPU_HIGH='100 - (avg(rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100) > 80'
ALERT_MEM_HIGH='(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100 > 90'
ALERT_DISK_HIGH='(1 - (node_filesystem_free_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"})) * 100 > 85'
ALERT_TARGET_DOWN='up == 0'

run_category() {
local category_name="${1:?Missing category name}"
printf '\n========================================\nCATEGORY: %s\n========================================\n' "$category_name"
}

validate_query() {
local expr="${1:?Missing PromQL expression}"
local resp status err
resp=$(curl -sS -G "${PROMETHEUS_URL}/api/v1/query" --data-urlencode "query=${expr}")
status=$(printf '%s' "$resp" | python3 -c "import sys, json; d=json.load(sys.stdin); print(d.get('status',''))")
if [ "$status" = "success" ]; then
return 0
fi
err=$(printf '%s' "$resp" | python3 -c "import sys, json; d=json.load(sys.stdin); print(d.get('error','Invalid query'))")
printf 'Invalid PromQL expression [%s]: %s\n' "$expr" "$err" >&2
return 1
}

run_query() {
local description="${1:?Missing description}"
local expr="${2:?Missing PromQL expression}"
printf -- '- %s\n' "$description"
if ! validate_query "$expr"; then
printf '  RESULT: FAIL\n'
return 1
fi
local raw_json
raw_json=$(pql_instant "$expr")
printf '%s' "$raw_json" | python3 -c "
import sys, json
d = json.load(sys.stdin)
res = d.get('data', {}).get('result', [])
if not res:
print('  Values: [empty result set]')
else:
for row in res[:5]:
    metric = row.get('metric', {})
    val = row.get('value', [None, ''])[1]
    label_str = ', '.join(f'{k}={v}' for k, v in metric.items())
    if label_str:
        print(f'  {label_str} => {val}')
    else:
        print(f'  value => {val}')
if len(res) > 5:
    print(f'  ... ({len(res)} total series)')
"
printf '  STATUS: PASS\n'
}

main() {
run_category "CPU"
run_query "CPU Utilization Percentage" "$CPU_UTIL"
run_query "CPU Rate by Mode (Percent)" "$CPU_BY_MODE"
run_query "CPU Rate by Core Excluding Idle/Iowait" "$CPU_EXCL_IDLE_IOWAIT"

run_category "Memory"
run_query "Memory Used Percentage" "$MEM_USED_PCT"
run_query "Memory Available (GiB)" "$MEM_AVAILABLE_GB"
run_query "Available Memory 1h Linear Trend" "$MEM_TREND"

run_category "Disk"
run_query "Disk Used Percentage (Non-Virtual FS)" "$DISK_USED_PCT"
run_query "Disk Read Rate (bytes/sec)" "$DISK_READ_RATE"
run_query "Disk Write Rate (bytes/sec)" "$DISK_WRITE_RATE"
run_query "Disk I/O Utilization Percentage" "$DISK_IO_UTIL"

run_category "Network"
run_query "Network Receive Rate (bytes/sec)" "$NET_RX_RATE"
run_query "Network Transmit Rate (bytes/sec)" "$NET_TX_RATE"
run_query "Network Error Rate (rx+tx errors/sec)" "$NET_ERR_RATE"
run_query "Top 3 Network Interfaces by Receive Rate" "$NET_TOP3"

run_category "Alert Thresholds"
run_query "Alert: High CPU (>80%)" "$ALERT_CPU_HIGH"
run_query "Alert: High Memory (>90%)" "$ALERT_MEM_HIGH"
run_query "Alert: High Root Disk (>85%)" "$ALERT_DISK_HIGH"
run_query "Alert: Target Down (up == 0)" "$ALERT_TARGET_DOWN"
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
main "$@"
fi
