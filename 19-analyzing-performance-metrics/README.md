# Analyzing Linux CPU, Memory, Disk, and Network Metrics with Prometheus and Grafana

## Objectives
- Install Prometheus (`v2.45.0`) and Node Exporter (`v1.6.0`) under a dedicated `prometheus` user and install Grafana OSS (`:3000`) connected to Prometheus (`:9090`).
- Write PromQL queries for CPU usage, per-core/mode CPU breakdowns, load average, context switches, memory/swap, disk usage, network rates/errors/drops, `iowait`, and 24-hour baselines.
- Build System Overview, CPU, and Network dashboards in Grafana, test with synthetic load, and configure alerting rules in `/etc/prometheus/alert_rules.yml`.

## Tools Used
- Prometheus (`prometheus`, `promtool`, `/api/v1/query`, `/api/v1/rules`, `/-/reload`)
- Node Exporter (`node_exporter`) & Grafana OSS (`:3000`)
- Linux & Load Testing (`systemd`, `journalctl`, `stress-ng`, `dd`, `curl`)

## Key Skills Demonstrated
- Authoring CPU, memory, filesystem, network, saturation, and baseline PromQL expressions
- Visualizing host performance metrics in Grafana with template variables and time controls
- Defining system resource alert rules and validating Prometheus configs and rules with `promtool`

## Troubleshooting Log
- **Fixed YAML list indentation in `prometheus.yml` and `alert_rules.yml`:** Nested list items (`- job_name:`, `- targets:`, `- name:`, `- alert:`) properly under their parent keys so `promtool` validation passes.
- **Replaced `apt-key add` with `/etc/apt/keyrings/`:** Added Grafana's GPG key to `/etc/apt/keyrings/grafana.gpg` with an explicit `signed-by` APT source entry.
