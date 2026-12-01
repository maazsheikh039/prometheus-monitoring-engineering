#!/usr/bin/env python3
import random
from http.server import HTTPServer, BaseHTTPRequestHandler


class MetricsHandler(BaseHTTPRequestHandler):
def do_GET(self):
    if self.path == '/metrics':
        deployment_success = random.randint(80, 100)
        deployment_failure = 100 - deployment_success
        response_time = random.uniform(0.1, 2.0)

        metrics = f"""# HELP deployment_success_rate Deployment success rate percentage
# TYPE deployment_success_rate gauge
deployment_success_rate {deployment_success}

# HELP deployment_failure_rate Deployment failure rate percentage
# TYPE deployment_failure_rate gauge
deployment_failure_rate {deployment_failure}

# HELP deployment_response_time Average deployment response time
# TYPE deployment_response_time gauge
deployment_response_time {response_time}

# HELP deployments_total Total number of deployments
# TYPE deployments_total counter
deployments_total {random.randint(100, 1000)}
"""

        self.send_response(200)
        self.send_header('Content-type', 'text/plain; version=0.0.4')
        self.end_headers()
        self.wfile.write(metrics.encode())
    else:
        self.send_response(404)
        self.end_headers()


if __name__ == '__main__':
server = HTTPServer(('localhost', 8081), MetricsHandler)
print("Custom metrics server starting on http://localhost:8081/metrics", flush=True)
server.serve_forever()
