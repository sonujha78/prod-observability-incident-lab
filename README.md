# Production Observability and Incident Response Lab

![ci](https://github.com/sonujha78/prod-observability-incident-lab/actions/workflows/ci.yml/badge.svg)

A small production-style system on one laptop that I broke on purpose, then detected, fixed and documented. No Kubernetes.

![Overview](docs/overview.png)

## Why I built it
Deploying an app is the easy part. On call, the job is to notice a problem before users report it, find the cause and write it down.

## Architecture
```mermaid
flowchart LR
  U[User] --> N[Nginx] --> A[FastAPI]
  A --> P[(PostgreSQL)]
  A --> R[(Redis)]
  E[Exporters, cAdvisor, Blackbox] --> M[Prometheus]
  A --> M
  M --> AM[Alertmanager] --> W[Webhook]
  C[Container logs] --> AL[Grafana Alloy] --> L[Loki]
  M --> G[Grafana]
  L --> G
```
Terraform creates the Docker network and volumes. Ansible prepares and hardens the host. GitHub Actions lints, builds and scans.

## Incident drills
| Incident | Alert | What fixed it |
|---|---|---|
| [App stopped](runbooks/service-down.md) | ServiceDown | Started the container |
| [CPU spike](runbooks/high-cpu.md) | ContainerHighCPU | Found the busy loop; CPU limit contained it |
| [Memory leak](postmortems/2026-12-11-app-oom.md) | ContainerHighMemory | OOM kill, restart policy recovered (leak not fixed by this) |
| [5xx spike](runbooks/high-error-rate.md) | HighErrorRate | Located the failing path in the logs |
| [DB connections](runbooks/db-connections.md) | DBConnectionsHigh | Terminated 90 idle sessions |
| [Slow query](postmortems/2026-12-11-slow-queries.md) | SlowRequests | Index: 211 ms to 0.2 ms |
| [Disk full](runbooks/disk-full.md) | DiskAlmostFull | Truncated the growing log |
| [TLS expiry](runbooks/cert-expiry.md) | CertExpiringSoon | Renewed and reloaded Nginx |

## Implementation steps
1. Repository skeleton, `.gitignore`, MIT license.
2. Ansible: UFW, SSH hardening, fail2ban, non-root `deploy` user.
3. Terraform: Docker network and six volumes.
4. API, PostgreSQL, Redis and Nginx with health checks and resource limits.
5. Prometheus with node, cAdvisor, Postgres, Nginx and Blackbox exporters.
6. Grafana golden-signals dashboard, provisioned from code.
7. Loki and Grafana Alloy for logs.
8. Alert rules, Alertmanager and a local webhook receiver.
9. Incident scripts, runbooks and postmortems.
10. CI: hadolint, yamllint, shellcheck, image build, Trivy.

![Dashboard](docs/golden-signals.png)
![Logs](docs/loki-logs.png)

## Challenges and fixes
| Problem | Cause | Fix |
|---|---|---|
| Ansible timed out asking for sudo | Ubuntu 26.04 defaults to sudo-rs, whose prompt was not recognised | `ansible_become_exe=/usr/bin/sudo.ws` |
| cAdvisor crash loop | Nil pointer panic in 0.56.1 on this host | 0.61.1 with `--docker_only=true` |
| Promtail in the original plan | End of life | Grafana Alloy |
| CI workflow rejected | `: ` inside an unquoted `run` line | Moved rules to `.yamllint` |
| CI lint failed | Unused loop variables (SC2034) | Renamed to `_` |

## Run it
Tested on Ubuntu 26.04 with Docker 29, Terraform 1.17 and Ansible core 2.20.

**Warning:** the playbook changes your host (firewall, SSH). Read it first. On other Ubuntu versions remove `ansible_become_exe` from `ansible/inventory.ini`.

```bash
(cd ansible && ansible-playbook playbook.yml -K)
(cd terraform && terraform init && terraform apply)
cp compose/.env.example compose/.env      # set real passwords
mkdir -p compose/certs && ./incidents/make_cert.sh 90
export COMPOSE_FILE=compose/app.yml:compose/monitoring.yml:compose/grafana.yml:compose/logging.yml:compose/alerting.yml:compose/chaos.yml:compose/tls.yml
docker compose up -d --build
```
API `:8080`, Grafana `:3000`, Prometheus `:9090`, Alertmanager `:9093` (all on localhost). `chaos.yml` enables the failure endpoints; never use it in real production.

Clean up with `./scripts/teardown.sh`.

## Limitations
- One app replica, so a restart is visible to users.
- Alerts go to a local webhook, not Slack or a pager.
- Self-signed certificate. cAdvisor runs privileged and Alloy reads the Docker socket.
- The `AppRestartLoop` rule has not been drilled. CI does not run application tests.

## Lessons learned
- A resolved alert does not mean the root cause is fixed.
- Resource limits turn a host problem into a one-container problem.
- Check status, exit code and logs before changing anything.
- Pin versions, including CI actions.

## License
MIT
