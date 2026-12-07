#!/usr/bin/env bash
# Builds the standalone Envoy example, starts it on 127.0.0.1:8446 and checks the handshake.
set -euo pipefail
cd "$(dirname "$0")"
source ../../lib/tls-check.sh
docker compose up -d --build >/dev/null 2>&1
trap 'docker compose down >/dev/null 2>&1' EXIT
sleep 3
docker compose exec -T envoy envoy --version | grep -o 'version: .*'
run_suite 127.0.0.1 8446
