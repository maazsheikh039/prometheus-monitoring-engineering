# Long-Term Prometheus Metrics Storage with Thanos and MinIO

## Objectives
- Install Prometheus (`v2.47.0`), Node Exporter (`v1.6.1`), Thanos (`v0.32.4`), and MinIO on Ubuntu and configure Prometheus with `external_labels` and `2h` TSDB blocks.
- Run `thanos-sidecar`, `thanos-query`, `thanos-store`, and `thanos-compactor` as `systemd` services backed by MinIO S3 object storage (`thanos-bucket`).
- Generate workload metrics, test instant and range queries through Thanos Query (`:10904`), and verify services, ports, rules, and storage via automated scripts.

## Tools Used
- Prometheus (`prometheus`, `promtool`, `external_labels`, `2h` TSDB blocks, alerting rules)
- Thanos (`thanos sidecar`, `thanos query`, `thanos store`, `thanos compact`)
- MinIO (`minio`, `mc`, S3-compatible bucket `thanos-bucket`)
- Node Exporter & Bash (`systemd`, `ss`, `nc`, `curl`, `python3`)

## Key Skills Demonstrated
- Architecting long-term Prometheus storage with Thanos Sidecar, Store Gateway, Compactor, and Query
- Configuring S3-compatible object storage backends and TSDB block lifecycle boundaries
- Validating unified metric queries, alerting rules, and component health across distributed observability daemons

## Troubleshooting Log
- **Fixed YAML list indentation in `prometheus.yml` and `thanos.yml`:** Nested list items properly under `scrape_configs`, `static_configs`, `groups`, and `rules` so `promtool check config` and `promtool check rules` succeed.
- **Set directory traverse permissions for `bucket.yml`:** Ensured non-login user `prometheus` can traverse `/home/$USER/thanos-lab/thanos/config/bucket.yml`.
- **Installed `net-tools` and `netcat-openbsd` and noted 2-hour block seal timing:** Prevented missing `netstat`/`nc` errors and clarified why `thanos-bucket` remains empty until 2-hour TSDB blocks finish sealing.
