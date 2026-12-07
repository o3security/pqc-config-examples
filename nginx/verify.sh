#!/usr/bin/env bash
# Builds the example, starts it on 127.0.0.1:8443 and checks the handshake.
set -euo pipefail
cd "$(dirname "$0")"
source ../lib/tls-check.sh
docker compose up -d --build >/dev/null 2>&1
trap 'docker compose down >/dev/null 2>&1' EXIT
sleep 2
docker compose exec -T nginx sh -c 'nginx -V 2>&1 | head -3'
run_suite 127.0.0.1 8443
