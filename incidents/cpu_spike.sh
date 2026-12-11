#!/usr/bin/env bash
# Burn CPU inside the app container for 3 minutes, then stop on its own.
set -euo pipefail
docker exec -d lab-app-1 timeout 180 python -c "while True: pass"
echo "CPU spike started at $(date +%T)"
