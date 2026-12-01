import random
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
import urllib.error
import urllib.request


def fetch(url: str) -> int:
try:
    with urllib.request.urlopen(url, timeout=3) as resp:
        resp.read()
        return resp.status
except urllib.error.HTTPError as exc:
    return exc.code
except Exception:
    return 0


def main() -> None:
rng = random.Random(2026)
duration_sec = 65
deadline = time.monotonic() + duration_sec
count = 0

with ThreadPoolExecutor(max_workers=8) as pool:
    futures = []
    while time.monotonic() < deadline:
        # 1. /?user_id=<random_integer> on port 5000 with >= 200 distinct user IDs
        uid_bad = rng.randint(1, 5000)
        futures.append(pool.submit(fetch, f"http://127.0.0.1:5000/?user_id={uid_bad}"))

        # 2. /api/users/<id> on both ports with id in 1..500
        uid_api = rng.randint(1, 500)
        futures.append(pool.submit(fetch, f"http://127.0.0.1:5000/api/users/{uid_api}"))
        futures.append(pool.submit(fetch, f"http://127.0.0.1:5001/api/users/{uid_api}"))

        # 3. /api/health on port 5001 only
        futures.append(pool.submit(fetch, "http://127.0.0.1:5001/api/health"))

        done_now = []
        for fut in list(futures):
            if fut.done():
                _ = fut.result()
                count += 1
                done_now.append(fut)
                if count % 20 == 0:
                    print(f"[progress] completed {count} requests", flush=True)
        for fut in done_now:
            futures.remove(fut)

        time.sleep(0.05)

    for fut in as_completed(futures):
        _ = fut.result()
        count += 1
        if count % 20 == 0:
            print(f"[progress] completed {count} requests", flush=True)

print(f"Traffic generation finished. Total completed requests: {count}", flush=True)


if __name__ == "__main__":
main()
