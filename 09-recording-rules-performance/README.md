# Prometheus Recording Rules: Multi-Group Hierarchy, Latency Benchmarking, and Rule Health

## Objectives
- Deploy Prometheus (`:9090`) and Node Exporter (`:9100`) as `systemd` services and configure a two-tier recording rule hierarchy (`node_base` at `15s` and `node_composite` at `30s`) following `level:metric:operation` naming.
- Benchmark raw PromQL query latency against recording rule equivalents across 5 iterations per query in `/opt/prometheus/bench.sh` and save results to `/tmp/bench_results.txt`.
- Build `/opt/prometheus/rule_health.sh` using internal `prometheus_rule_*` metrics to monitor rule evaluation duration, last group duration, and evaluation failures.

## Tools Used
- Prometheus (`prometheus`, `promtool`, recording rules, `/api/v1/query`, `/api/v1/rules`, `/api/v1/targets`)
- Node Exporter (`node_exporter`)
- Linux & Scripting (`systemd`, `bash`, `curl`, `python3`)

## Key Skills Demonstrated
- Hierarchical recording rule design separating base metrics (`node_base`) from derived composite metrics (`node_composite`)
- PromQL query latency benchmarking and statistical mean/percentage comparison
- Internal Prometheus rule observability (`prometheus_rule_evaluation_duration_seconds`, `prometheus_rule_evaluation_failures_total`, `prometheus_rule_group_last_duration_seconds`) and runtime failure diagnostics

## Troubleshooting Log
- **Fixed YAML list indentation in `prometheus.yml` and `recording_rules.yml`:** Indented list items (`rule_files`, `static_configs`, `targets`, `groups`, `rules`) properly so `promtool check config` and `promtool check rules` pass.
- **Used `--data-urlencode` in `/opt/prometheus/bench.sh`:** Prevented URL query-string breakage when benchmarking PromQL expressions containing `/` mountpoint filters and comparison/arithmetic operators.
