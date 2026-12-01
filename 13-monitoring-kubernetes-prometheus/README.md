# Monitoring Kubernetes with Prometheus Service Discovery in Minikube

## Objectives
- Stand up a single-node Kubernetes cluster on Ubuntu using Docker, `kubectl`, and Minikube (`2` CPUs, `4096` MiB RAM) with automated toolchain verification (`verify-env.sh`).
- Deploy Prometheus from scratch in the `monitoring` namespace with RBAC (`ServiceAccount`, `ClusterRole`, `ClusterRoleBinding`), `kubernetes_sd_configs` (`node`, `pod`, `endpoints`), a host-mounted `node-exporter` `DaemonSet`, `kube-state-metrics`, and an annotated 3-replica `nginx` workload in `monitoring-demo`.
- Query live cluster node counts, running pod counts, namespace pod counts, and top CPU/memory pods via `cluster-report.sh`.

## Tools Used
- Kubernetes & Minikube (`minikube`, `kubectl`, `DaemonSet`, `Deployment`, `ConfigMap`, `RBAC`)
- Prometheus (`prom/prometheus`, `kubernetes_sd_configs`, relabeling, `/api/v1/query`)
- Exporters (`prom/node-exporter`, `kube-state-metrics`) & `nginx`
- Docker & Bash (`docker-ce`, `curl`, `python3`)

## Key Skills Demonstrated
- Authoring raw Kubernetes RBAC and Prometheus `kubernetes_sd_configs` relabeling rules for nodes, cAdvisor, endpoints, and annotated pods
- Host-level metrics collection in Kubernetes via `hostNetwork`/`hostPID` `node-exporter` DaemonSets
- Programmatic PromQL reporting over `kubectl port-forward` with proper lifecycle cleanup

## Troubleshooting Log
- **Added `kube-state-metrics` (`07-kube-state-metrics.yaml`) and endpoint discovery:** Supplied `kube_node_info`, `kube_pod_status_phase`, and `kube_pod_info` metrics required by `cluster-report.sh` queries 1–3.
- **Used `sg docker -c` for immediate group activation:** Executed `docker` and `minikube` commands under the newly assigned `docker` group without requiring an interactive logout/login cycle.
