# End-to-End Prometheus Monitoring and Alerting Architecture

## Objectives
- Deploy a multi-component Prometheus monitoring stack (`prometheus`, `node_exporter`, `process_exporter`, and `alertmanager`) as isolated `systemd` services on Linux.
- Configure multi-job target scraping, PromQL resource queries, and threshold-based alert rules (`InstanceDown`, `HighCPUUsage`, `HighMemoryUsage`).
- Validate end-to-end alerting lifecycle using synthetic CPU load generation and HTTP API verification.

## Tools Used
- Prometheus (`prometheus`, `promtool`)
- Node Exporter (`node_exporter`) & Process Exporter (`process-exporter`)
- Alertmanager (`alertmanager`, `amtool`)
- Linux (`systemd`, `bash`, `curl`, `jq`, `ss`, `psmisc`)

## Key Skills Demonstrated
- Multi-service observability stack architecture and least-privilege `systemd` service isolation
- YAML configuration and rule validation using `promtool` and `amtool`
- PromQL query authoring (`irate`, `rate`, aggregation by `instance`) and live alert pipeline testing

## Troubleshooting Log
- **Fixed YAML indentation bugs across four configuration files:** Corrected list-item indentation in `/etc/prometheus/prometheus.yml`, `/etc/process-exporter/config.yml`, `/etc/alertmanager/alertmanager.yml`, and `/etc/prometheus/alert_rules.yml` so all services start without parse failures.
- **Added modern socket inspection and prerequisite tooling:** Included `ss` alongside legacy `netstat`, plus `jq` and `psmisc` (`killall`) for API verification and stress-test cleanup.
