# Runbook: SlowRequests

**Alert:** p95 latency above 1s for 1m (warning)

## Diagnose
1. `docker compose logs postgres | grep duration` - which query is slow?
2. `EXPLAIN ANALYZE <query>;` - look for a sequential scan on a large table.

## Fix
`CREATE INDEX CONCURRENTLY` on the filtered column (does not block writes).

## Drill result (2026-12-11)
3,000,000 rows without an index, 8 parallel users: queries took 1.5-2.4s and
Postgres CPU alerted. Single query: 211 ms before the index, 0.2 ms after.
