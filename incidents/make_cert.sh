#!/usr/bin/env bash
# Usage: make_cert.sh <days>  - create a self-signed certificate
openssl req -x509 -newkey rsa:2048 -nodes -days "$1" -subj "/CN=nginx" \
  -keyout compose/certs/server.key -out compose/certs/server.crt 2>/dev/null
openssl x509 -in compose/certs/server.crt -noout -enddate
