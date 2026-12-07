#!/usr/bin/env bash
# Builds the example, starts it on 127.0.0.1:8444 and checks the handshake.
set -euo pipefail
cd "$(dirname "$0")"
source ../lib/tls-check.sh
docker compose up -d --build >/dev/null 2>&1
trap 'docker compose down >/dev/null 2>&1' EXIT
sleep 2
docker compose exec -T apache sh -c 'httpd -v | head -1; apk info -v 2>/dev/null | grep ^libssl'
docker compose exec -T apache httpd -t
run_suite 127.0.0.1 8444
