import os
import time

import redis
from fastapi import FastAPI, HTTPException, Request
from prometheus_client import Counter, Histogram, make_asgi_app
from psycopg_pool import ConnectionPool

app = FastAPI()
pool = ConnectionPool(min_size=1, max_size=int(os.getenv("DB_POOL_SIZE", "5")), timeout=3, open=True)
cache = redis.Redis(host=os.getenv("REDIS_HOST", "redis"), socket_timeout=2)

REQUESTS = Counter("http_requests_total", "HTTP requests", ["method", "path", "status"])
LATENCY = Histogram("http_request_duration_seconds", "Request latency", ["path"])
app.mount("/metrics", make_asgi_app())


@app.middleware("http")
async def track(request: Request, call_next):
    start, status = time.time(), 500
    try:
        response = await call_next(request)
        status = response.status_code
        return response
    finally:
        route = request.scope.get("route")
        path = route.path if route else "other"
        REQUESTS.labels(request.method, path, status).inc()
        LATENCY.labels(path).observe(time.time() - start)


@app.get("/health")
def health():
    try:
        with pool.connection() as conn:
            conn.execute("SELECT 1")
        cache.ping()
    except Exception as exc:
        raise HTTPException(503, f"dependency failed: {type(exc).__name__}")
    return {"status": "ok"}


@app.get("/items")
def items():
    with pool.connection() as conn:
        rows = conn.execute("SELECT id, name FROM items ORDER BY id LIMIT 50").fetchall()
    return {"hits": cache.incr("items_hits"), "items": [{"id": r[0], "name": r[1]} for r in rows]}


if os.getenv("CHAOS") == "1":
    hoard = []

    @app.post("/chaos/leak")
    def leak(mb: int = 10):
        hoard.append(b"x" * (mb * 1024 * 1024))
        return {"held_mb": sum(len(x) for x in hoard) // 1048576}

    @app.get("/chaos/error")
    def error():
        raise HTTPException(500, "simulated failure")

    @app.get("/chaos/search")
    def search(user_id: int = 42):
        with pool.connection() as conn:
            row = conn.execute("SELECT count(*) FROM events WHERE user_id = %s", (user_id,)).fetchone()
        return {"count": row[0]}
