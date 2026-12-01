#!/usr/bin/env python3
from http.server import HTTPServer, BaseHTTPRequestHandler
import json
import datetime


class WebhookHandler(BaseHTTPRequestHandler):
def do_POST(self):
    content_length = int(self.headers.get('Content-Length', 0))
    post_data = self.rfile.read(content_length)

    try:
        alert_data = json.loads(post_data.decode('utf-8'))
        timestamp = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")

        print(f"\n[{timestamp}] ALERT RECEIVED:", flush=True)
        print("=" * 50, flush=True)

        for alert in alert_data.get('alerts', []):
            status = alert.get('status', 'unknown')
            alert_name = alert.get('labels', {}).get('alertname', 'Unknown')
            summary = alert.get('annotations', {}).get('summary', 'No summary')
            description = alert.get('annotations', {}).get('description', 'No description')

            print(f"Status: {status.upper()}", flush=True)
            print(f"Alert: {alert_name}", flush=True)
            print(f"Summary: {summary}", flush=True)
            print(f"Description: {description}", flush=True)
            print("-" * 30, flush=True)

        self.send_response(200)
        self.send_header('Content-type', 'application/json')
        self.end_headers()
        self.wfile.write(b'{"status": "received"}')

    except Exception as e:
        print(f"Error processing webhook: {e}", flush=True)
        self.send_response(400)
        self.end_headers()


if __name__ == '__main__':
server = HTTPServer(('localhost', 5001), WebhookHandler)
print("Webhook server starting on http://localhost:5001", flush=True)
print("Waiting for alerts...", flush=True)
server.serve_forever()
