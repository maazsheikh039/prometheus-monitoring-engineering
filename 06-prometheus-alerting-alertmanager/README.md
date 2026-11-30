# Prometheus Alert Rules and Alertmanager Notification Pipeline

## Objectives
- Configure Prometheus alert rules (`HighCPUUsage`, `HighMemoryUsage`, `DiskSpaceLow`, `ServiceDown`) and validate syntax with `promtool`.
- Deploy Alertmanager with email templates, inhibition rules, and a webhook receiver (`send_resolved: true`).
- Test end-to-end alert evaluation, webhook delivery, and alert resolution using a CPU stress script and Python webhook listener.

## Tools Used
- Prometheus (`prometheus`, `promtool`, PromQL alerting rules)
- Alertmanager (`alertmanager`, `amtool`, `email_configs`, `webhook_configs`, `inhibit_rules`)
- Node Exporter (`node_exporter`)
- Linux & Python 3 (`systemd`, `bash`, `mailutils`/`postfix`, `http.server`, `curl`)

## Key Skills Demonstrated
- Threshold-based PromQL alert rule engineering with `for` durations, severity labels, and annotations
- Alertmanager routing, grouping, inhibition rules, and webhook/email notification integration
- Live incident simulation (`cpu_stress.sh`) and end-to-end alert lifecycle verification

## Troubleshooting Log
- **Fixed YAML list indentation in `prometheus.yml`, `alert_rules.yml`, and `alertmanager.yml`:** Aligned list items beneath `targets`, `rules`, `receivers`, and `webhook_configs` so `promtool` and `amtool` validate cleanly.
- **Automated non-interactive `postfix` installation:** Preseeded `debconf` selections before installing `mailutils` to avoid blocking prompts during lab setup.
