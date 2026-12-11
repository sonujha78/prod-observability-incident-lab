# Runbook: CertExpiringSoon

**Alert:** TLS certificate expires in less than 14 days (warning)

## Diagnose
`openssl x509 -in compose/certs/server.crt -noout -enddate`

## Fix
Renew, then reload without downtime: `docker compose exec nginx nginx -s reload`
Automate renewal (for example certbot) on a real domain.

## Drill result (2026-12-11)
A 5-day certificate fired the alert; a 90-day one resolved it.
