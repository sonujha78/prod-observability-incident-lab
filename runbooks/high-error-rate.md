# Runbook: HighErrorRate

**Alert:** more than 5% of requests return 5xx for 1m (critical)

## Diagnose
1. Grafana, "Errors (5xx %)" panel - when did it start?
2. Loki: `{service="nginx"} |= "\" 500 "` - which path is failing?
3. `docker compose logs --tail 50 app`

## Fix
- Started after a release: roll back.
- Dependency failure: fix `postgres` or `redis` first.

## Drill result (2026-12-11)
Requests to `/chaos/error` raised the error rate. The alert fired and the
failing path was found in the nginx logs.
