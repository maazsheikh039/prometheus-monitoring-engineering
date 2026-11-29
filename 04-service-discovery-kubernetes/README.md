# Static and Kubernetes Dynamic Service Discovery with Prometheus

## Objectives
- Configure file-based static service discovery (`file_sd_configs`) with target relabeling and live reload (`/-/reload`) against mock HTTP metric endpoints.
- Provision a multi-node local Kubernetes cluster using `kind` and deploy annotated workloads (`sample-web-app`, `api-service`, and `dynamic-service`).
- Configure RBAC, `ClusterRole`/`ClusterRoleBinding`, and `kubernetes_sd_configs` (`endpoints`, `node`, `pod`, `service`) to dynamically discover targets as pods and services scale.

## Tools Used
- Prometheus (`prom/prometheus`, `file_sd_configs`, `kubernetes_sd_configs`, relabeling)
- Kubernetes (`kubectl`, `kind`, RBAC, `ConfigMap`, `Deployment`, `Service`)
- Docker (`docker`) & Python 3 (`http.server`, `socketserver`)
- Linux (`bash`, `curl`, `pkill`)

## Key Skills Demonstrated
- Static file-based vs. Kubernetes dynamic service discovery architecture and annotation-driven scrape relabeling
- Kubernetes RBAC least-privilege scoping (`get`, `list`, `watch` on cluster resources) and Prometheus deployment in Kubernetes
- Dynamic scaling validation and automated target discovery responsiveness testing via bash and the Prometheus HTTP API

## Troubleshooting Log
- **Fixed YAML indentation errors across Prometheus and Kubernetes manifests:** Corrected list-item indentation in `static-targets.yml`, `config/prometheus.yml`, `kind-config.yml`, `sample-app.yml`, `prometheus-rbac.yml`, `prometheus-k8s-config.yml`, `prometheus-deployment.yml`, and `dynamic-service.yml`.
- **Preserved lab artifacts prior to cleanup:** Copied all generated manifests and scripts into `~/lab04-artifacts/` before tearing down the `kind` cluster and `~/prometheus-lab` directory.
