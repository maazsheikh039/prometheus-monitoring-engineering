# Prometheus Troubleshooting Guide

## Common Issues and Solutions

### 1. Configuration Issues

**Problem**: Prometheus fails to start or reload due to configuration or rule errors  
**Symptoms**: Service fails to start/reload; `journalctl` or `promtool` reports YAML syntax, duplicate `job_name`, or `scrape_timeout` greater than `scrape_interval`  
**Solution**:
- Validate config with `promtool check config /etc/prometheus/prometheus.yml`
- Validate rule files with `promtool check rules /etc/prometheus/rules/*.yml`
- Ensure job names are unique and `scrape_timeout` is less than `scrape_interval`
- Reload cleanly with `curl -X POST http://localhost:9090/-/reload` (requires `--web.enable-lifecycle`)

### 2. Target Scraping Issues

**Problem**: Targets appear `DOWN` in `/api/v1/targets` or the Prometheus web UI  
**Symptoms**: Scrape errors (`connection refused`, `no such host`, `404 Not Found`, or context deadline exceeded) and missing target series  
**Solution**:
- Verify target process is running and listening (`ss -tlnp`)
- Test endpoint directly with `curl -v http://<target>:<port>/metrics`
- Verify DNS resolution, `metrics_path`, scrape interval/timeout, and firewall/security-group rules

### 3. Permission Issues

**Problem**: Prometheus cannot read configuration files or write TSDB blocks  
**Symptoms**: `permission denied` errors in `journalctl -u prometheus` or systemd startup failure  
**Solution**:
- Ensure `prometheus` user owns `/etc/prometheus`, `/etc/prometheus/prometheus.yml`, and `/var/lib/prometheus`
- Keep config file permissions readable (`0644`) for the `prometheus` service user
- Confirm `User=prometheus` and `Group=prometheus` in `/etc/systemd/system/prometheus.service`

### 4. Resource Issues

**Problem**: Prometheus hits high memory usage, slow queries, or disk exhaustion  
**Symptoms**: OOM kills, slow PromQL evaluation, or `/var/lib/prometheus` filling up  
**Solution**:
- Check memory and disk usage (`free -h`, `df -h`, `du -sh /var/lib/prometheus`)
- Tune `--storage.tsdb.retention.time` / `--storage.tsdb.retention.size`
- Reduce high-cardinality labels and use recording rules for heavy queries

## Debugging Commands
