# Advanced Prometheus & Alertmanager Alerting Strategies

## Objectives
- Deploy Prometheus (`v2.47.0`), Node Exporter (`v1.6.1`), and Alertmanager (`v0.26.0`) as locked-down `systemd` services under non-login users with mode `640` configurations.
- Implement single-threshold (`HighCPUUsage`, `CriticalCPUUsage`), composite (`SystemUnderStress`), and `predict_linear` (`DiskSpaceRunningOut`) PromQL alerting rules and validate transitions under `stress-ng` load.
- Configure severity and alert-type routing trees (`/critical`, `/warning`, `/capacity`), instance-scoped inhibition rules, and a Python HTTP webhook receiver on port `5001`.

## Tools Used
- Prometheus (`prometheus`, `promtool`, `irate()`, `predict_linear()`, `/-/reload`)
- Alertmanager (`alertmanager`, `amtool`, routing trees, `inhibit_rules`, `webhook_configs`)
- Node Exporter (`node_exporter`) & Python 3 (`http.server`)
- Linux & Load Testing (`systemd`, `stress-ng`, `curl`, `ss`)

## Key Skills Demonstrated
- Authoring multi-condition composite (`and`) and predictive (`predict_linear`) PromQL alert rules
- Designing Alertmanager routing hierarchies and inhibition rules to prevent alert fatigue
- Implementing end-to-end webhook receivers and validating alert lifecycles under controlled load

## Troubleshooting Log
- **Replaced `wget -fsSL` with `curl -fsSL`:** `wget` rejects `curl`-style `-fsSL` flags; switching to `curl -fsSL` ensured clean archive downloads.
- **Fixed YAML list indentation in `prometheus.yml`, `alert_rules.yml`, and `alertmanager.yml`:** Nested list items properly under parent mapping keys so `promtool` and `amtool` checks pass.
- **Adjusted alert firing wait to 150s for `HighCPUUsage`:** Accounted for `for: 2m` plus `group_wait: 30s` so the alert transitions to `firing` and reaches `/warning` before inspection.
