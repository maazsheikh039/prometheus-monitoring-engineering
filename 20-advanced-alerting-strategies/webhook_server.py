#!/usr/bin/env python3
import json
from http.server import HTTPServer, BaseHTTPRequestHandler
from datetime import datetime, timezone

class WebhookHandler(BaseHTTPRequestHandler):
def do_POST(self):
    length = int(self.headers.get('Content-Length', 0))
    body = self.rfile.read(length)
    try:
        payload = json.loads(body.decode('utf-8'))
        ts = datetime.now(timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')
        print(f"\n{'='*60}", flush=True)
        print(f"Webhook received at {ts}  endpoint={self.path}", flush=True)
        for alert in payload.get('alerts', []):
            labels = alert.get('labels', {})
            annotations = alert.get('annotations', {})
            print(f"  alertname : {labels.get('alertname', 'unknown')}", flush=True)
            print(f"  status    : {alert.get('status', 'unknown')}", flush=True)
            print(f"  severity  : {labels.get('severity', 'unknown')}", flush=True)
            print(f"  instance  : {labels.get('instance', 'unknown')}", flush=True)
            print(f"  summary   : {annotations.get('summary', 'none')}", flush=True)
            print(f"  ---", flush=True)
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b'{"status":"ok"}')
    except Exception as exc:
        print(f"Parse error: {exc}", flush=True)
        self.send_response(400)
        self.end_headers()

def log_message(self, fmt, *args):
    pass

HTTPServer(('0.0.0.0', 5001), WebhookHandler).serve_forever()
