# Monitoring Jenkins CI/CD Pipelines and Deployments with Prometheus and Alertmanager

## Objectives
- Install and run Prometheus (`:9090`), Jenkins (`:8080` with the Prometheus metrics plugin), Node Exporter (`:9100`), and Alertmanager (`:9093`) on Ubuntu.
- Configure `/etc/prometheus/jenkins_rules.yml` for CI/CD and deployment alerts (`JenkinsDown`, `JenkinsBuildFailure`, `JenkinsHighBuildDuration`, `JenkinsQueueBacklog`, `JenkinsExecutorUtilization`, `LowDeploymentSuccessRate`, `HighDeploymentResponseTime`) and route webhooks to `webhook_receiver.py` (`:5001`).
- Publish custom deployment metrics via `custom_metrics.py` (`:8081`), run sample Freestyle and Pipeline jobs in Jenkins, and verify metrics and alerts end-to-end.

## Tools Used
- Prometheus (`prometheus`, `promtool`, `/api/v1/targets`, `/api/v1/rules`, `/-/reload`)
- Jenkins (`jenkins`, Prometheus metrics plugin, Freestyle & Declarative Pipeline jobs)
- Alertmanager (`alertmanager`, `amtool`, `webhook_configs`) & Node Exporter (`node_exporter`)
- Python 3 (`http.server`) & Linux (`systemd`, `curl`)

## Key Skills Demonstrated
- Integrating CI/CD build/queue/executor telemetry and custom deployment metrics into Prometheus
- Authoring CI/CD operational alert rules and wiring Alertmanager webhook receivers
- Validating Prometheus and Alertmanager configurations and testing alert lifecycle behavior

## Troubleshooting Log
- **Fixed YAML list indentation and scrape-job field placement:** Corrected list indentation in `prometheus.yml`, `alertmanager.yml`, and `jenkins_rules.yml` and moved `metrics_path` and `scrape_interval` onto the `scrape_config` entry.
- **Replaced `apt-key add` with `/etc/apt/keyrings/`:** Configured the Jenkins APT repository with an explicit `signed-by` keyring path compatible with current Ubuntu releases.
