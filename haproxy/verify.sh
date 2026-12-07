#!/usr/bin/env bash
# Builds the example, starts it on 127.0.0.1:8445 and checks the handshake.
set -euo pipefail
cd "$(dirname "$0")"
source ../lib/tls-check.sh
docker compose up -d --build >/dev/null 2>&1
trap 'docker compose down >/dev/null 2>&1' EXIT
sleep 2
docker compose exec -T haproxy sh -c 'haproxy -v | head -1; haproxy -vv | grep -i "SSL library"; haproxy -c -f /usr/local/etc/haproxy/haproxy.cfg'
run_suite 127.0.0.1 8445
