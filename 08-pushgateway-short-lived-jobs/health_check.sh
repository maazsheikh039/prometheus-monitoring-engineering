#!/bin/bash

PUSHGATEWAY_URL="http://localhost:9091"
PROMETHEUS_URL="http://localhost:9090"

echo "=== Pushgateway and Prometheus Health Check ==="

if curl -s "${PUSHGATEWAY_URL}/-/healthy" > /dev/null; then
echo "1. Pushgateway: OK"
else
echo "1. Pushgateway: FAILED"
fi

if curl -s "${PROMETHEUS_URL}/-/healthy" > /dev/null; then
echo "2. Prometheus: OK"
else
echo "2. Prometheus: FAILED"
fi

SCRAPE_RESULT=$(curl -s "${PROMETHEUS_URL}/api/v1/query?query=up{job=\"pushgateway\"}" | \
python3 -c "import sys, json; data=json.load(sys.stdin); r=data['data']['result']; print(r[0]['value'][1] if r else '0')" 2>/dev/null)

if [ "$SCRAPE_RESULT" = "1" ]; then
echo "3. Prometheus is scraping Pushgateway: OK"
else
echo "3. Prometheus is scraping Pushgateway: FAILED"
fi

RULES_RESULT=$(curl -s "${PROMETHEUS_URL}/api/v1/rules" | \
python3 -c "import sys, json; data=json.load(sys.stdin); print(len(data['data']['groups']))" 2>/dev/null)
echo "4. Loaded rule groups: ${RULES_RESULT:-0}"

ALERTS_RESULT=$(curl -s "${PROMETHEUS_URL}/api/v1/alerts" | \
python3 -c "import sys, json; data=json.load(sys.stdin); a=[x for x in data['data']['alerts'] if x['state']=='firing']; print(len(a))" 2>/dev/null)
echo "5. Firing alerts: ${ALERTS_RESULT:-0}"

echo "Health check completed."
