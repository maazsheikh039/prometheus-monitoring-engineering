# Multi-Exporter Prometheus Observability Stack (Node, MySQL, and Blackbox Exporters)

## Objectives
- Deploy and integrate Node Exporter (`:9100`), MySQL Exporter (`:9104`), and Blackbox Exporter (`:9115`) with Prometheus (`:9090`) as `systemd` services.
- Configure Blackbox HTTP (`http_2xx`) and TCP (`tcp_connect`) probe jobs with Prometheus target relabeling.
- Build Bash monitoring dashboards and synthetic CPU/memory/disk/database load tests to validate end-to-end metric collection.

## Tools Used
- Prometheus (`prometheus`, `promtool`, target relabeling)
- Exporters (`node_exporter`, `mysqld_exporter`, `blackbox_exporter`)
- MySQL Server (`mysql`) & `stress-ng`
- Linux (`systemd`, `bash`, `curl`, `python3`)

## Key Skills Demonstrated
- Multi-exporter architecture, least-privilege service accounts, and `systemd` unit management
- Blackbox Exporter probe module configuration (`http_2xx`, `tcp_connect`, `icmp`) and `__param_target` relabeling
- Automated CLI observability reporting (`monitoring_dashboard.sh`) and synthetic load validation

## Troubleshooting Log
- **Copied console assets and fixed YAML list indentation in `/etc/prometheus/prometheus.yml`:** Added `consoles` and `console_libraries` to `/etc/prometheus/` and properly indented `targets` and `relabel_configs` lists so `promtool check config` and `prometheus.service` start cleanly.
- **Fixed Python `KeyError` in target health verification:** Updated `/api/v1/targets` parser to read `target['labels']['job']` and `target['labels']['instance']`.
- **Excluded plaintext database credential config from version control:** Replaced `/etc/mysql_exporter.cnf` with a sanitized `mysql_exporter.cnf.example` template.
