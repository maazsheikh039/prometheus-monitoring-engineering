#!/usr/bin/env bash
set -euo pipefail

LOCAL_PORT=19090
PROM_URL="http://127.0.0.1:${LOCAL_PORT}"
PF_PID=""

cleanup() {
if [ -n "${PF_PID}" ] && kill -0 "${PF_PID}" 2>/dev/null; then
kill "${PF_PID}" 2>/dev/null || true
wait "${PF_PID}" 2>/dev/null || true
fi
}
trap cleanup EXIT

kubectl port-forward -n monitoring svc/prometheus-service "${LOCAL_PORT}:9090" >/tmp/lab13-pf.log 2>&1 &
PF_PID=$!

READY=0
for _ in $(seq 1 30); do
if curl -fsS "${PROM_URL}/-/ready" >/dev/null 2>&1; then
READY=1
break
fi
sleep 0.5
done

if [ "${READY}" -ne 1 ]; then
echo "Error: Timed out waiting for kubectl port-forward on port ${LOCAL_PORT}" >&2
exit 1
fi

query_prom() {
local expr="$1"
local resp
if ! resp=$(curl -fsS -G "${PROM_URL}/api/v1/query" --data-urlencode "query=${expr}"); then
echo "Error: Failed to query Prometheus API for expression: ${expr}" >&2
exit 1
fi

local status
status=$(python3 -c 'import sys,json; print(json.load(sys.stdin).get("status",""))' <<<"${resp}")
if [ "${status}" != "success" ]; then
echo "Error: Non-success status (${status}) from Prometheus API for expression: ${expr}" >&2
exit 1
fi
printf '%s' "${resp}"
}

R1=$(query_prom 'count(kube_node_info)')
R2=$(query_prom 'count(kube_pod_status_phase{phase="Running"})')
R3=$(query_prom 'count(kube_pod_info{namespace="monitoring-demo"})')
R4=$(query_prom 'topk(1, rate(container_cpu_usage_seconds_total{pod!=""}[5m]))')
R5=$(query_prom 'topk(1, container_memory_usage_bytes{pod!=""})')

python3 - "${R1}" "${R2}" "${R3}" "${R4}" "${R5}" <<'PY'
import sys, json

r1, r2, r3, r4, r5 = [json.loads(x)["data"]["result"] for x in sys.argv[1:6]]

def scalar_val(res):
if not res:
    return "0"
return str(int(float(res[0]["value"][1])))

def top_pod(res, is_mib=False):
if not res:
    return "none (no samples yet)"
m = res[0].get("metric", {})
pod = m.get("pod", "unknown")
ns = m.get("namespace", "unknown")
val = float(res[0]["value"][1])
if is_mib:
    return f"{ns}/{pod} ({val / (1024 * 1024):.2f} MiB)"
return f"{ns}/{pod} ({val:.6f} cores/s)"

print(f"1. Total cluster nodes: {scalar_val(r1)}")
print(f"2. Total running pods across all namespaces: {scalar_val(r2)}")
print(f"3. Pods in monitoring-demo namespace: {scalar_val(r3)}")
print(f"4. Highest 5m CPU rate pod: {top_pod(r4, is_mib=False)}")
print(f"5. Highest memory usage pod (MiB): {top_pod(r5, is_mib=True)}")
PY
