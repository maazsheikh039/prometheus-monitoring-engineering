#!/usr/bin/env python3
import os
import random
import sys
import threading
import time
from wsgiref.simple_server import make_server, WSGIRequestHandler
from prometheus_client import CollectorRegistry, Counter, Gauge, Histogram, generate_latest, CONTENT_TYPE_LATEST


class TrafficSimulator:
def __init__(self, seed_rng: int) -> None:
    """Initialise counters and histogram state. seed_rng controls randomness."""
    self._rng = random.Random(seed_rng)
    self._lock = threading.Lock()
    self._registry = CollectorRegistry()

    self._endpoints = ["/api/v1/orders", "/api/v1/users", "/api/v1/search", "/healthz"]
    self._methods = ["GET", "POST", "PUT"]
    self._status_codes = ["200", "200", "200", "201", "400", "500"]
    self._buckets = (0.05, 0.1, 0.25, 0.5, 1.0, 2.5)

    self.requests_total = Counter(
        "app_http_requests_total",
        "Total simulated HTTP requests processed",
        ["method", "status_code", "endpoint"],
        registry=self._registry,
    )
    self.request_duration = Histogram(
        "app_request_duration_seconds",
        "Simulated HTTP request duration in seconds",
        ["endpoint"],
        buckets=self._buckets,
        registry=self._registry,
    )
    self.active_sessions = Gauge(
        "app_active_sessions",
        "Current simulated active user sessions",
        registry=self._registry,
    )

    # Prime initial observations so first scrape has realistic data
    self.active_sessions.set(self._rng.randint(120, 320))
    self.tick()

def tick(self) -> None:
    """Advance simulation by one step: increment counters, record observations, update gauge."""
    with self._lock:
        batch_size = self._rng.randint(8, 25)
        for _ in range(batch_size):
            endpoint = self._rng.choice(self._endpoints)
            method = "GET" if endpoint == "/healthz" else self._rng.choice(self._methods)
            status = "200" if endpoint == "/healthz" else self._rng.choice(self._status_codes)
            inc_val = self._rng.randint(1, 5)
            self.requests_total.labels(
                method=method,
                status_code=status,
                endpoint=endpoint,
            ).inc(inc_val)

            # Generate varied latency observations spanning all buckets (0.05 .. 2.5)
            bucket_choice = self._rng.random()
            if bucket_choice < 0.45:
                latency = self._rng.uniform(0.01, 0.09)
            elif bucket_choice < 0.80:
                latency = self._rng.uniform(0.10, 0.48)
            elif bucket_choice < 0.95:
                latency = self._rng.uniform(0.50, 1.20)
            else:
                latency = self._rng.uniform(1.25, 2.40)
            self.request_duration.labels(endpoint=endpoint).observe(latency)

        current = self.active_sessions._value.get()
        delta = self._rng.randint(-25, 25)
        next_sessions = max(50, min(500, int(current) + delta))
        self.active_sessions.set(next_sessions)

def get_registry(self):
    """Return the prometheus_client CollectorRegistry containing all metrics."""
    return self._registry


def make_app(simulator: TrafficSimulator, tick_interval_seconds: float):
"""
Return a callable WSGI application that:
- Calls simulator.tick() on every request to /metrics
- Responds with the current registry output in text/plain; version=0.0.4 format
- Returns 404 for all other paths
"""
last_tick = [0.0]

def app(environ, start_response):
    path = environ.get("PATH_INFO", "")
    if path != "/metrics":
        start_response("404 Not Found", [("Content-Type", "text/plain; charset=utf-8")])
        return [b"Not Found\n"]

    now = time.monotonic()
    if tick_interval_seconds <= 0 or (now - last_tick[0]) >= tick_interval_seconds:
        simulator.tick()
        last_tick[0] = now

    output = generate_latest(simulator.get_registry())
    headers = [
        ("Content-Type", CONTENT_TYPE_LATEST),
        ("Content-Length", str(len(output))),
    ]
    start_response("200 OK", headers)
    return [output]

return app


class QuietHandler(WSGIRequestHandler):
def log_message(self, format, *args):
    pass


if __name__ == "__main__":
port = int(os.environ.get("EXPORTER_PORT", sys.argv[1] if len(sys.argv) > 1 else "8080"))
seed = int(os.environ.get("EXPORTER_SEED", sys.argv[2] if len(sys.argv) > 2 else "42"))
interval = float(os.environ.get("TICK_INTERVAL", "0.0"))

sim = TrafficSimulator(seed_rng=seed)
wsgi_app = make_app(sim, tick_interval_seconds=interval)
with make_server("0.0.0.0", port, wsgi_app, handler_class=QuietHandler) as httpd:
    print(f"Traffic exporter serving on :{port} (seed={seed})", flush=True)
    httpd.serve_forever()
