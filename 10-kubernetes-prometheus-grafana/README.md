# Kubernetes Monitoring with Prometheus, kube-prometheus-stack, and Grafana

## Objectives
- Install Docker, `k3s`, `kubectl`, and Helm on Ubuntu and deploy `kube-prometheus-stack` in the `monitoring` namespace via a declarative `values.yaml` file (`15d` retention, Grafana on NodePort `30300`, Alertmanager, Node Exporter, and `kube-state-metrics` enabled).
- Define a `PrometheusRule` covering pod crash-looping, node memory pressure above `80%`, and non-Running pods exceeding 5 minutes, and generate load with `progrium/stress`.
- Import two Grafana dashboards (`30s` refresh, `1h` window) exclusively via the Grafana HTTP API and validate alert transitions, elevated CPU (`>60%`), and post-cleanup recovery (`<20%`).

## Tools Used
- Kubernetes (`k3s`, `kubectl`, `PrometheusRule`, `Deployment`, `Service`)
- Helm (`prometheus-community/kube-prometheus-stack`, `values.yaml`)
- Prometheus & Grafana HTTP APIs (`/api/v1/rules`, `/api/v1/alerts`, `/api/datasources`, `/api/dashboards/db`, `/api/ds/query`)
- Linux & `progrium/stress`

## Key Skills Demonstrated
- Declarative Helm values configuration without ad-hoc `--set` overrides for required stack settings
- Prometheus Operator `PrometheusRule` authoring, label selector alignment, and PromQL workload/node queries
- API-driven Grafana dashboard lifecycle management and end-to-end load/alert/recovery verification

## Troubleshooting Log
- **Aligned `PrometheusRule` labels with `Prometheus.spec.ruleSelector`:** Looked up the active `ruleSelector` label on the `Prometheus` CR so Prometheus Operator loads the custom alerting rules into `/api/v1/rules`.
- **Resolved Grafana datasource UID dynamically before dashboard import:** Queried `/api/datasources`, standardized the Prometheus datasource name, and injected the live `uid` into both dashboard JSON payloads prior to `POST /api/dashboards/db`.
