# Scaling Prometheus with Hierarchical Federation

## Objectives
- Deploy a two-tier Prometheus federation topology (`cluster-a` on `:9090`, `cluster-b` on `:9091`, and `federation` on `:9092`) with independent Node Exporters (`:9100`, `:9101`).
- Author cross-cluster recording rules (`cluster:node_cpu_utilisation:avg1m`, `cluster:node_memory_available_bytes:avg`, `global:node_cpu_utilisation:avg1m`) and a `FederationTargetDown` alert rule on the global instance.
- Build a Python `prometheus_client` WSGI traffic simulator (`traffic_exporter.py`) across two clusters and validate cross-cluster request rates, p95 latency quantiles, `honor_labels` provenance, and a `< 2000` active head-series cardinality budget.

## Tools Used
- Prometheus (`prometheus`, `promtool`, `/federate`, `honor_labels: true`, `external_labels`, recording & alerting rules)
- Node Exporter (`node_exporter`)
- Python 3 (`prometheus_client`, `wsgiref.simple_server`)
- Linux & Bash (`systemd`, `curl`, `ss`)

## Key Skills Demonstrated
- Hierarchical Prometheus federation design with selective `match[]` filtering and label preservation
- Cross-cluster PromQL aggregation and histogram p95 quantile calculation across federated clusters
- Custom WSGI Prometheus exporter engineering and TSDB head-series cardinality governance

## Troubleshooting Log
- **Replaced `wget -fsSL` with `curl -fsSL`:** `wget` rejects `curl`-style `-fsSL` flags; switching to `curl -fsSL` ensured reliable binary downloads.
- **Fixed YAML list indentation across all Prometheus configs and `rules.yml`:** Nested list items properly under `scrape_configs`, `static_configs`, `params`, `rule_files`, `groups`, and `rules`.
- **Included `_bucket`, `_sum`, and `_count` suffixes in `match[]`:** Ensured histogram series for `app_request_duration_seconds` are exported over `/federate` so global `histogram_quantile(0.95, ...)` queries evaluate accurately.
