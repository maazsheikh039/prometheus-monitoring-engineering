# Prometheus Pushgateway for Short-Lived Batch and Cron Jobs

## Objectives
- Install and run Pushgateway (`:9091`) with file persistence (`--persistence.file`) and Prometheus (`:9090`) with `honor_labels: true` as `systemd` services.
- Author short-lived batch, variable-error, and scheduled maintenance scripts that push counters and gauges over HTTP to Pushgateway.
- Configure batch job alerting rules (`BatchJobFailed`, `BatchJobHighErrorRate`, `BatchJobNotRunRecently`, `MaintenanceTasksFailed`), run a stack health check, and validate restart persistence and `DELETE` cleanup.

## Tools Used
- Prometheus (`prometheus`, `promtool`, alerting rules, `honor_labels: true`)
- Prometheus Pushgateway (`pushgateway`, HTTP text exposition & `DELETE` API)
- Linux & Bash (`systemd`, `bash`, `curl`, `bc`, `python3`)

## Key Skills Demonstrated
- Ephemeral/batch workload telemetry push architecture and label preservation (`honor_labels: true`)
- Batch failure, error-ratio, and stale-execution alert rule design and validation with `promtool check rules`
- Pushgateway state persistence across restarts and stale metric cleanup via HTTP `DELETE`

## Troubleshooting Log
- **Fixed YAML list indentation in `prometheus.yml` and `batch_jobs.yml`:** Indented list entries under `rule_files`, `static_configs`, and `rules` so `promtool` validation and Prometheus rule reloading succeed without syntax errors.
