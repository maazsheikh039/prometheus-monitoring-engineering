#!/usr/bin/env bash
set -euo pipefail

PROMETHEUS_URL="http://localhost:9090"
FAILURES_FOUND=0

rule_health_check() {
local metric_name="$1"
local promql="$metric_name"

if [ "$metric_name" = "prometheus_rule_evaluation_duration_seconds" ]; then
promql='histogram_quantile(0.99, sum by (rule_group, le) (rate(prometheus_rule_evaluation_duration_seconds_bucket[5m])))'
fi

local parsed
parsed=$(curl -fsS -G "${PROMETHEUS_URL}/api/v1/query" \
--data-urlencode "query=${promql}" | python3 -c '
import sys, json

metric_name = sys.argv[1]
payload = json.load(sys.stdin)
results = payload.get("data", {}).get("result", [])

for item in results:
metric = item.get("metric", {})
group = metric.get("rule_group") or metric.get("group") or "unknown"
val_str = item.get("value", [None, "0"])[1]
try:
    val = float(val_str)
except (TypeError, ValueError):
    val = 0.0
if metric_name == "prometheus_rule_evaluation_failures_total":
    print(f"[{metric_name}] rule_group={group} failures={int(round(val))}")
    if val > 0:
        print("FLAG_FAILURE=1")
elif metric_name == "prometheus_rule_evaluation_duration_seconds":
    print(f"[{metric_name}] rule_group={group} p99_seconds={val:.6f}")
else:
    print(f"[{metric_name}] rule_group={group} last_duration_seconds={val:.6f}")
' "$metric_name")

while IFS= read -r line; do
[ -z "$line" ] && continue
if [ "$line" = "FLAG_FAILURE=1" ]; then
  FAILURES_FOUND=1
else
  printf '%s\n' "$line"
fi
done <<< "$parsed"
}

rule_health_check "prometheus_rule_evaluation_duration_seconds"
rule_health_check "prometheus_rule_evaluation_failures_total"
rule_health_check "prometheus_rule_group_last_duration_seconds"

if [ "$FAILURES_FOUND" -ne 0 ]; then
echo "RULE HEALTH DEGRADED" >&2
exit 1
fi

echo "All rule groups healthy."
exit 0
