# Runbook: ServiceDown

**Alert:** `probe_success == 0 or up == 0` for 30s (critical)
**Impact:** users cannot reach the API.

## Diagnose
1. `docker compose ps -a` - which container is stopped or unhealthy?
2. `docker compose logs --tail 50 app nginx`
3. `curl -i localhost:8080/health` - 502 means the app is unreachable, 503 means a dependency failed.

## Fix
- Container stopped: `docker compose start app`
- Dependency failed: check `postgres` and `redis` first.

## Verify
Health returns 200 and the webhook shows `[RESOLVED]`.

## Drill result (2026-12-11)
Stopped `app` on purpose. Alerts fired for the app target and the health probe,
and both resolved after `docker compose start app`.
