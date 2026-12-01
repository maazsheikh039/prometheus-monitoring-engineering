import random
import time
from flask import Flask, jsonify, request
from prometheus_client import Counter, Gauge, generate_latest, CONTENT_TYPE_LATEST


class NonCompliantApp:
def __init__(self) -> None:
    self._rng = random.Random(42)
    self.create_metrics()

def create_metrics(self) -> None:
    """
    Instantiate all prometheus_client metric objects.
    Must create: bare-named Counter, high-cardinality Counter with
    labels ['method','endpoint','status','user_id','session_id','ip_address'],
    unit-free Gauge for memory, unit-free Gauge for disk.
    """
    self.bare_counter = Counter(
        "requests",
        "Bare counter missing namespace prefix and _total suffix",
    )
    self.high_card_counter = Counter(
        "http_requests_total",
        "High cardinality counter with unbounded labels",
        ["method", "endpoint", "status", "user_id", "session_id", "ip_address"],
    )
    self.memory_gauge = Gauge(
        "memory_usage",
        "Unit-free memory gauge",
    )
    self.disk_gauge = Gauge(
        "disk_usage",
        "Unit-free disk gauge",
    )

def _random_identity(self) -> tuple[str, str, str]:
    uid = str(self._rng.randint(1, 1_000_000))
    sid = f"sess-{self._rng.randint(100_000, 999_999_999)}"
    ip = (
        f"{self._rng.randint(1, 223)}."
        f"{self._rng.randint(0, 255)}."
        f"{self._rng.randint(0, 255)}."
        f"{self._rng.randint(1, 254)}"
    )
    return uid, sid, ip

def _update_fake_gauges(self) -> None:
    self.memory_gauge.set(round(self._rng.uniform(30.0, 85.0), 2))
    self.disk_gauge.set(round(self._rng.uniform(20.0, 90.0), 2))

def home(self) -> tuple:
    """
    Increment all counters using a randomly generated user_id,
    session_id, and ip_address on every request.
    Return a JSON response and HTTP 200.
    """
    uid, sid, ip = self._random_identity()
    self.bare_counter.inc()
    self.high_card_counter.labels(
        method=request.method,
        endpoint=request.path,
        status="200",
        user_id=uid,
        session_id=sid,
        ip_address=ip,
    ).inc()
    self._update_fake_gauges()
    return jsonify({"app": "non-compliant", "route": "/", "user_id": uid}), 200

def get_user(self, user_id: str) -> tuple:
    """
    Increment the high-cardinality counter using the raw path segment
    as the endpoint label value (e.g. '/api/users/4821').
    Return a JSON response and HTTP 200.
    """
    uid, sid, ip = self._random_identity()
    raw_endpoint = f"/api/users/{user_id}"
    self.bare_counter.inc()
    self.high_card_counter.labels(
        method=request.method,
        endpoint=raw_endpoint,
        status="200",
        user_id=uid,
        session_id=sid,
        ip_address=ip,
    ).inc()
    self._update_fake_gauges()
    return jsonify({"app": "non-compliant", "user_id": user_id, "session_id": sid}), 200


app = Flask(__name__)
bad_service = NonCompliantApp()


@app.route("/", methods=["GET"])
def route_home():
return bad_service.home()


@app.route("/api/users/<user_id>", methods=["GET"])
def route_get_user(user_id: str):
return bad_service.get_user(user_id)


@app.route("/metrics", methods=["GET"])
def route_metrics():
return generate_latest(), 200, {"Content-Type": CONTENT_TYPE_LATEST}


if __name__ == "__main__":
app.run(host="0.0.0.0", port=5000)
