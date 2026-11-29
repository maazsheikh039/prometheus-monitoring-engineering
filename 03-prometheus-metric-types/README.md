# Prometheus Metric Types: Counter, Gauge, Histogram, and Summary

## Objectives
- Instrument a Python Flask service with Counter, Gauge, Histogram, and Summary metrics using `prometheus_client`.
- Scrape live application and Prometheus metrics at configurable intervals (`5s` and `15s`).
- Query rates, rolling gauge aggregations, histogram percentiles, summary quantiles, SLA ratios, and cardinality, and validate alerting rules with `promtool`.

## Tools Used
- Prometheus (`prometheus`, `promtool`) & PromQL
- Python 3 (`flask`, `prometheus_client`)
- Linux (`bash`, `curl`, `pkill`, `nohup`)

## Key Skills Demonstrated
- Application metric instrumentation and selecting appropriate metric types (`Counter`, `Gauge`, `Histogram`, `Summary`)
- PromQL query engineering (`rate`, `histogram_quantile`, `avg_over_time`, `max_over_time`, error rates, SLA compliance, and series cardinality checks)
- Alert rule authoring and syntax validation via `promtool check rules` and `promtool check config`

## Troubleshooting Log
- **Fixed YAML indentation bugs in `prometheus.yml` and `alert_rules.yml`:** Indented `- targets:` and `scrape_interval` properly under `sample-app` and indented `- alert:` entries under `rules:` so `promtool` validation passes.
- **Handled modern `pip` environment restrictions and cleaned imports:** Added `--break-system-packages` for `pip3` installs and removed an unused `request` import in `sample_app.py`.
