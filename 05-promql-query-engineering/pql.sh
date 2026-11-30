#!/usr/bin/env bash
set -euo pipefail

PROMETHEUS_URL="${PROMETHEUS_URL:-http://localhost:9090}"

pql_instant() {
local query="${1:?Missing PromQL query}"
local resp status err
resp=$(curl -fsS -G "${PROMETHEUS_URL}/api/v1/query" --data-urlencode "query=${query}")
status=$(printf '%s' "$resp" | python3 -c "import sys, json; d=json.load(sys.stdin); print(d.get('status',''))")
if [ "$status" != "success" ]; then
err=$(printf '%s' "$resp" | python3 -c "import sys, json; d=json.load(sys.stdin); print(d.get('error','Unknown error'))")
printf 'PromQL instant query failed: %s\n' "$err" >&2
return 1
fi
printf '%s\n' "$resp"
}

pql_range() {
local query="${1:?Missing PromQL query}"
local start_epoch="${2:?Missing start epoch}"
local end_epoch="${3:?Missing end epoch}"
local step="${4:?Missing step}"
local resp status err
resp=$(curl -fsS -G "${PROMETHEUS_URL}/api/v1/query_range" \
--data-urlencode "query=${query}" \
--data-urlencode "start=${start_epoch}" \
--data-urlencode "end=${end_epoch}" \
--data-urlencode "step=${step}")
status=$(printf '%s' "$resp" | python3 -c "import sys, json; d=json.load(sys.stdin); print(d.get('status',''))")
if [ "$status" != "success" ]; then
err=$(printf '%s' "$resp" | python3 -c "import sys, json; d=json.load(sys.stdin); print(d.get('error','Unknown error'))")
printf 'PromQL range query failed: %s\n' "$err" >&2
return 1
fi
printf '%s\n' "$resp"
}
