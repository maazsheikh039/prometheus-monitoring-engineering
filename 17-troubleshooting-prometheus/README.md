# Troubleshooting Prometheus Configurations, Scraping, and Logs

## Objectives
- Install Prometheus (`v2.45.0`) and Node Exporter (`v1.6.0`) under a dedicated `prometheus` user on Ubuntu.
- Validate valid, syntax-broken, logical-error, and rule files with `promtool check config` and `promtool check rules`.
- Diagnose failing scrape targets, apply and reload a clean config via `/-/reload`, run verbose debug logging and `promtool query`, and author health, problem-simulation, diagnostic, and documentation files.

## Tools Used
- Prometheus (`prometheus`, `promtool`, `/api/v1/targets`, `/-/reload`, `--log.level=debug`)
- Node Exporter (`node_exporter`)
- Linux & Bash (`systemd`, `journalctl`, `ss`, `curl`, `python3`)

## Key Skills Demonstrated
- Validating YAML syntax, logical constraints, and alerting rules with `promtool`
- Diagnosing scrape target reachability, permissions, and configuration errors without downtime
- Building repeatable health checks, fault-simulation scripts, and diagnostic bundles

## Troubleshooting Log
- **Fixed YAML list indentation and scrape-item nesting:** Corrected list indentation and moved `scrape_interval`, `scrape_timeout`, and `metrics_path` onto the `scrape_config` job block.
- **Used `ss -tlnp` and dynamic query timestamps:** Replaced missing `netstat` calls with `ss -tlnp` and queried a current 10-minute window in `promtool query range`.
- **Closed Markdown fence in troubleshooting guide:** Added the trailing ```` ``` ```` delimiter in `~/prometheus-troubleshooting-guide.md`.
