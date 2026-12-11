# Runbook: DiskAlmostFull

**Alert:** root disk above 90% or lab disk above 80% for 1m (critical)

## Diagnose
`df -h`, then `sudo du -ah <mount> | sort -rh | head`

## Fix
Empty a growing log with `truncate -s 0 <file>`, then add log rotation.

## Drill result (2026-12-11)
`app.log` filled a 200 MB virtual disk to 91%. Truncating it resolved the alert.
