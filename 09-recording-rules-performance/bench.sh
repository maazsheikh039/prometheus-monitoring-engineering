#!/usr/bin/env bash
set -euo pipefail

PROMETHEUS_URL="http://localhost:9090"

bench_query() {
local description="$1"
local query="$2"
local iterations="$3"
local total_ms="0"

for _ in $(seq 1 "$iterations"); do
local elapsed_s
elapsed_s=$(curl -fsS -G "${PROMETHEUS_URL}/api/v1/query" \
  --data-urlencode "query=${query}" \
  -o /dev/null \
  -w "%{time_total}")
total_ms=$(python3 -c "import sys; print(float(sys.argv[1]) + float(sys.argv[2]) * 1000.0)" "$total_ms" "$elapsed_s")
done

local mean_ms
mean_ms=$(python3 -c "import sys; print(f'{float(sys.argv[1]) / int(sys.argv[2]):.3f}')" "$total_ms" "$iterations")
printf '%s: %s ms\n' "$description" "$mean_ms"
LAST_MEAN_MS="$mean_ms"
}

RAW_CPU='100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)'
RULE_CPU='node:cpu_utilization:rate5m'

RAW_MEM='(1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes) * 100'
RULE_MEM='node:memory_utilization:ratio * 100'

RAW_COMP='(0.40 * (100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100))) + (0.35 * ((1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes) * 100)) + (0.25 * ((1 - (node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"})) * 100))'
RULE_COMP='node:system_pressure:score'

bench_query "Pair 1 Raw - CPU utilization" "$RAW_CPU" 5
RAW_CPU_MS="$LAST_MEAN_MS"
bench_query "Pair 1 Rule - CPU utilization" "$RULE_CPU" 5
RULE_CPU_MS="$LAST_MEAN_MS"

bench_query "Pair 2 Raw - Memory utilization" "$RAW_MEM" 5
RAW_MEM_MS="$LAST_MEAN_MS"
bench_query "Pair 2 Rule - Memory utilization" "$RULE_MEM" 5
RULE_MEM_MS="$LAST_MEAN_MS"

bench_query "Pair 3 Raw - System pressure composite" "$RAW_COMP" 5
RAW_COMP_MS="$LAST_MEAN_MS"
bench_query "Pair 3 Rule - System pressure composite" "$RULE_COMP" 5
RULE_COMP_MS="$LAST_MEAN_MS"

python3 -c '
import sys

pairs = [
("Pair 1 (CPU utilization)", float(sys.argv[1]), float(sys.argv[2])),
("Pair 2 (Memory utilization)", float(sys.argv[3]), float(sys.argv[4])),
("Pair 3 (System pressure composite)", float(sys.argv[5]), float(sys.argv[6])),
]

for label, raw_ms, rule_ms in pairs:
if raw_ms <= 0 or rule_ms <= 0:
    print(f"Summary {label}: unable to compute percentage delta due to zero timing")
    continue
if rule_ms < raw_ms:
    pct = ((raw_ms - rule_ms) / raw_ms) * 100.0
    print(f"Summary {label}: Recording rule was faster by {pct:.2f}% ({rule_ms:.3f} ms vs {raw_ms:.3f} ms)")
else:
    pct = ((rule_ms - raw_ms) / rule_ms) * 100.0
    print(f"Summary {label}: Raw expression was faster by {pct:.2f}% ({raw_ms:.3f} ms vs {rule_ms:.3f} ms)")
' "$RAW_CPU_MS" "$RULE_CPU_MS" "$RAW_MEM_MS" "$RULE_MEM_MS" "$RAW_COMP_MS" "$RULE_COMP_MS"
