# Prometheus TSDB Retention Policies and Storage Lifecycle Engineering

## Objectives
- Configure Prometheus (`:9090`) and Node Exporter (`:9100`) with dual time-based (`--storage.tsdb.retention.time`) and size-based (`--storage.tsdb.retention.size`) TSDB retention policies.
- Build synthetic Python metric exporters (`custom_metrics.py` and multi-port load generators) to simulate high-frequency scrape ingestion (`1s`–`2s` intervals).
- Monitor TSDB disk footprint, block counts, head statistics (`/api/v1/status/tsdb`), and retention cleanup behavior using custom CLI dashboards and diagnostic scripts.

## Tools Used
- Prometheus (`prometheus`, `promtool`, TSDB retention flags, `/api/v1/status/tsdb`, `/api/v1/status/config`)
- Node Exporter (`node_exporter`)
- Python 3 (`http.server`, `socketserver`)
- Linux & Bash (`systemd`, `bash`, `curl`, `jq`, `du`, `df`)

## Key Skills Demonstrated
- TSDB storage capacity planning with combined time and size retention circuit breakers
- Automated retention policy rollout and validation across development and production profiles
- Synthetic cardinality/frequency load generation and live TSDB block/head observability

## Troubleshooting Log
- **Fixed YAML list indentation across all `/etc/prometheus/prometheus.yml` templates:** Indented `- targets:` under `static_configs:` in Subtasks 1.2, 2.1, and 2.3 so `promtool check config` and `/-/reload` succeed.
- **Enabled `allow_reuse_address` on Python `TCPServer` instances:** Prevented `Address already in use` socket bind errors when restarting `custom_metrics.py` and multi-port metric generators during repeated tests.
