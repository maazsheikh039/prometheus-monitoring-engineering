import random
import time
import psutil
from flask import Flask, jsonify, request
from prometheus_client import Counter, Gauge, Histogram, Info, generate_latest, CONTENT_TYPE_LATEST


class CompliantApp:
def __init__(self) -> None:
    self._start_time = time.monotonic()
    self._rng = random.Random(101)
    self.create_metrics()

def create_metrics(self) -> None:
    """
    Instantiate: Info metric for build metadata, Counter with labels
    ['method','handler','status_code'], Histogram with labels
    ['method','handler'] and explicit buckets, Gauge for active_users,
    Gauge for memory_usage_ratio (0-1), Gauge for disk_usage_bytes,
    Counter with label ['error_type'].
    """
    self.build_info = Info(
        "myapp_service_build",
        "Build metadata for compliant application",
    )
    self.build_info.info({"version": "1.0.0", "runtime": "flask"})

    self.http_requests_total = Counter(
        "myapp_http_requests_total",
        "Total HTTP requests served with bounded labels",
        ["method", "handler", "status_code"],
    )
    self.request_duration_seconds = Histogram(
        "myapp_http_request_duration_seconds",
        "HTTP request duration in seconds",
        ["method", "handler"],
        buckets=[0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1.0, 2.5, 5.0],
    )
    self.active_users = Gauge(
        "myapp_session_active_users",
        "Current active user sessions",
    )
    self.memory_usage_ratio = Gauge(
        "myapp_memory_usage_ratio",
        "Host memory utilization ratio between 0 and 1",
    )
    self.disk_usage_bytes = Gauge(
        "myapp_disk_usage_bytes",
        "Host root filesystem used bytes",
    )
    self.errors_total = Counter(
        "myapp_application_errors_total",
        "Application errors categorized by bounded error_type",
        ["error_type"],
    )
    self._update_system_gauges()

def _update_system_gauges(self) -> None:
    vm = psutil.virtual_memory()
    du = psutil.disk_usage("/")
    self.memory_usage_ratio.set(min(1.0, max(0.0, vm.percent / 100.0)))
    self.disk_usage_bytes.set(float(du.used))
    self.active_users.set(self._rng.randint(10, 150))

def record_request(
    self,
    handler: str,
    method: str,
    status_code: int,
    duration_seconds: float,
) -> None:
    """
    Increment the request counter and observe the duration histogram.
    Called from every route handler before returning a response.
    """
    self.http_requests_total.labels(
        method=method,
        handler=handler,
        status_code=str(status_code),
    ).inc()
    self.request_duration_seconds.labels(
        method=method,
        handler=handler,
    ).observe(max(0.0, float(duration_seconds)))

def home(self) -> tuple:
    """
    Measure wall-clock duration, update system gauges using psutil,
    call record_request, return JSON and HTTP 200.
    """
    t0 = time.perf_counter()
    self._update_system_gauges()
    time.sleep(self._rng.uniform(0.002, 0.04))
    duration = time.perf_counter() - t0
    self.record_request("home", request.method, 200, duration)
    return jsonify({"app": "compliant", "handler": "home", "status": "ok"}), 200

def get_user(self, user_id: int) -> tuple:
    """
    Reject user_id outside [1, 9999] with HTTP 400.
    Measure duration, call record_request with appropriate status_code.
    """
    t0 = time.perf_counter()
    self._update_system_gauges()
    time.sleep(self._rng.uniform(0.003, 0.06))
    if user_id < 1 or user_id > 9999:
        self.errors_total.labels(error_type="invalid_user_id").inc()
        duration = time.perf_counter() - t0
        self.record_request("get_user", request.method, 400, duration)
        return jsonify({"error": "user_id out of range [1, 9999]"}), 400

    duration = time.perf_counter() - t0
    self.record_request("get_user", request.method, 200, duration)
    return jsonify({"app": "compliant", "user_id": user_id, "status": "ok"}), 200

def health(self) -> tuple:
    """
    Return JSON with status and uptime_seconds.
    Call record_request with handler='health'.
    """
    t0 = time.perf_counter()
    self._update_system_gauges()
    uptime = round(time.monotonic() - self._start_time, 3)
    duration = time.perf_counter() - t0
    self.record_request("health", request.method, 200, duration)
    return jsonify({"status": "healthy", "uptime_seconds": uptime}), 200


app = Flask(__name__)
good_service = CompliantApp()


@app.route("/", methods=["GET"])
def route_home():
return good_service.home()


@app.route("/api/users/<int:user_id>", methods=["GET"])
def route_get_user(user_id: int):
return good_service.get_user(user_id)


@app.route("/api/health", methods=["GET"])
def route_health():
return good_service.health()


@app.route("/metrics", methods=["GET"])
def route_metrics():
return generate_latest(), 200, {"Content-Type": CONTENT_TYPE_LATEST}


if __name__ == "__main__":
app.run(host="0.0.0.0", port=5001)
