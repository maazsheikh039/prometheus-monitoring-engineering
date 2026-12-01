# Prometheus Metric Best Practices, Cardinality Control, and SLO Rules

## Objectives
- Install Prometheus (`v2.45.0`), Node Exporter (`v1.6.1`), and Grafana OSS on Ubuntu and run a non-compliant Flask app (`:5000`, `job="bad-app"`) alongside a compliant Flask app (`:5001`, `job="good-app"`).
- Drive multi-endpoint traffic with `generate_traffic.py` and compare series cardinality between unbounded labels (`user_id`, `session_id`, `ip_address`, raw paths) and bounded labels (`method`, `handler`, `status_code`).
- Author recording rules and SLO alerting rules (`HighErrorRate`, `HighMemoryUsage`, `ApplicationDown`) and provision a 2x2 comparison dashboard via the Grafana HTTP API.

## Tools Used
- Prometheus (`prometheus`, `promtool`, recording rules, alerting rules, `/api/v1/query`, `/api/v1/rules`)
- Node Exporter (`node_exporter`) & Grafana OSS (`:3000`, HTTP API)
- Python 3 (`Flask`, `prometheus_client`, `psutil`) & Linux (`systemd`, `curl`, `jq`)

## Key Skills Demonstrated
- Enforcing Prometheus naming conventions, unit suffixes (`_total`, `_seconds`, `_bytes`, `_ratio`), explicit histogram buckets, and bounded label cardinality
- Pre-computing expensive aggregations via recording rules and defining SLO alerts with `humanizePercentage` annotations
- Automating Grafana datasource configuration and 2x2 dashboard provisioning through the REST API

## Troubleshooting Log
- **Fixed YAML list indentation in `prometheus.yml` and rule files:** Nested list entries properly under `scrape_configs`, `static_configs`, `groups`, and `rules` so `promtool` validation passes.
- **Made Grafana datasource setup idempotent via `/api/datasources`:** Checked existing datasources first so pre-existing or newly created `Prometheus` sources both point cleanly to `http://localhost:9090`.
