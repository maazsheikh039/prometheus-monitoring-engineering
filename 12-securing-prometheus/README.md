# Securing Prometheus with TLS Encryption, Nginx Reverse Proxy, and RBAC

## Objectives
- Configure Prometheus (`:9090`) with TLS (`tls_server_config`) and X.509 certificates, and run Node Exporter (`:9100`) alongside it.
- Deploy Nginx (`:443` / `:80`) as a reverse proxy enforcing HTTPS redirection, HTTP basic authentication, and role-based access control (`admin`, `viewer`, `readonly`).
- Automate end-to-end security and access-control checks using `~/security_test.sh`.

## Tools Used
- Prometheus (`prometheus`, `promtool`, `tls_server_config`, HTTPS scrape config)
- Node Exporter (`node_exporter`)
- Nginx (`reverse proxy`, `ssl_protocols TLSv1.2 TLSv1.3`, `auth_basic`, `map` RBAC) & `htpasswd`
- OpenSSL (`openssl`) & Bash (`systemd`, `curl`, `ss`)

## Key Skills Demonstrated
- TLS certificate generation and Prometheus server/scrape encryption configuration
- Reverse proxy hardening with HTTP-to-HTTPS redirection and path-level RBAC enforcement
- Automated verification of TLS handshakes, authentication gates, and role permissions

## Troubleshooting Log
- **Fixed YAML list indentation in `/etc/prometheus/prometheus.yml`:** Properly nested `scheme`, `tls_config`, `static_configs`, and `- targets:` under the `prometheus` scrape job so `promtool check config` succeeds.
- **Excluded private TLS keys and `.htpasswd` credential stores from Git:** Kept `/etc/ssl/prometheus/prometheus.key` and `/etc/nginx/.htpasswd*` out of version control and sanitized example credentials in `security_test.sh`.
