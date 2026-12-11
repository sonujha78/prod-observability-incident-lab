# Runbook: DBConnectionsHigh

**Alert:** more than 80% of Postgres max_connections in use (critical)

## Diagnose
`select application_name, state, count(*) from pg_stat_activity group by 1,2 order by 3 desc;`

## Fix
Terminate only the offending sessions:
`select pg_terminate_backend(pid) from pg_stat_activity where application_name='<name>' and state='idle';`
Then fix the client: pool size, connection leaks, idle timeouts.

## Drill result (2026-12-11)
90 idle sessions from `drill` fired the alert. Terminating them resolved it.
