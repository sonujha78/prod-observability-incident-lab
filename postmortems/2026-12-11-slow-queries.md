# Postmortem: slow search queries (drill)

**Date:** 2026-12-11 | **Type:** planned drill

## Impact
Search queries took 1.5 to 2.4 s under 8 parallel users.

## Detection
`SlowRequests` and `ContainerHighCPU` (postgres) fired.

## Root cause
No index on `events.user_id`, so each request scanned 3,000,000 rows.

## Resolution
`CREATE INDEX CONCURRENTLY`. A single query went from 211 ms to 0.2 ms.

## Action items
- Check `EXPLAIN ANALYZE` for new queries before release.
- Keep the slow query log on.
