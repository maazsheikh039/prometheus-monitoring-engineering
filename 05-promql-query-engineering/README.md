# PromQL Query Engineering and Validated Telemetry Library

## Objectives
- Deploy Prometheus and Node Exporter as `systemd` services and verify active scrape targets via the HTTP API.
- Build a reusable Bash PromQL API client (`pql.sh`) supporting instant and range queries with error checking.
- Implement label selectors, regex matchers, `rate()`, `increase()`, `predict_linear()`, aggregations, and a validated 19-query `query_library.sh` suite across CPU, memory, disk, network, and alert thresholds.

## Tools Used
- Prometheus (`prometheus`, `promtool`, PromQL, HTTP API `/api/v1/query` & `/api/v1/query_range`)
- Node Exporter (`node_exporter`)
- Linux (`bash`, `curl`, `python3`, `systemd`, `ss`)

## Key Skills Demonstrated
- PromQL selector filtering (`=`, `!=`, `=~`, `!~`), counter rate/increase calculations, and linear capacity forecasting (`predict_linear`)
- Aggregation operators (`sum`, `sum by`, `count`, `topk`, `bottomk`) and automated PromQL syntax validation
- Modular Bash scripting (`pql.sh` and `query_library.sh`) suitable for CI validation and operational diagnostics

## Troubleshooting Log
- **Fixed YAML indentation in `/etc/prometheus/prometheus.yml`:** Indented `- targets:` two spaces beneath `static_configs:` so `promtool check config` and `prometheus.service` pass validation cleanly.
- **Enforced strict error handling in `pql.sh` and `validate_query`:** Checked Prometheus API `status` fields and exited non-zero with error messages on malformed PromQL expressions.
