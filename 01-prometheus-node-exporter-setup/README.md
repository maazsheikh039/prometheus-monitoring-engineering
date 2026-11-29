# Prometheus Server and Node Exporter Setup

## Objectives
- Install and run Prometheus and Node Exporter as managed `systemd` services on Linux.
- Configure scrape targets for Prometheus self-monitoring and host OS metrics every 15 seconds.
- Validate configuration syntax, verify target health and TSDB storage, and execute PromQL queries via the HTTP API.

## Tools Used
- Prometheus (`prometheus`, `promtool`)
- Node Exporter (`node_exporter`)
- Linux (`systemd`, `curl`, `ss`, `netstat`, `lynx`, `apt`)
- PromQL & Prometheus HTTP API (`/api/v1/query`, `/api/v1/targets`, `/api/v1/status/config`)

## Key Skills Demonstrated
- Linux service account isolation (`--no-create-home --shell /bin/false`) and `systemd` unit authoring
- YAML configuration validation with `promtool check config`
- Metric scraping verification, port/process diagnostics, and PromQL rate/aggregation queries

## Troubleshooting Log
- **Fixed YAML indentation bug in `prometheus.yml`:** Indented `- targets:` two spaces beneath `static_configs:` for both `prometheus` and `node_exporter` jobs so configuration validation succeeds.
- **Addressed outdated release tags and legacy `netstat` tooling:** Added version lookup support for newer releases and included `ss` alongside `netstat` for socket checks.
