# Runbook: ContainerHighCPU

**Alert:** container above 80% of its CPU limit for 1m (warning)

## Diagnose
1. `docker stats --no-stream` - which container?
2. `docker top <container>` - which process?

## Fix
- Stray process: stop it, or restart the container.
- Real load: raise `cpus` or scale out, then fix the hot code path.

## Drill result (2026-12-11)
A busy loop in `lab-app-1` held CPU at its 0.5 core limit. Alert fired and the
process was identified. The loop exits by itself after 180s.
