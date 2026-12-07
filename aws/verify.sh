#!/usr/bin/env bash
# Checks the key exchange on YOUR OWN ALB/NLB/CloudFront hostname. Read-only:
# it makes ordinary TLS handshakes and calls no AWS API.
#   ./verify.sh app.example.com
set -euo pipefail
cd "$(dirname "$0")"
[ $# -eq 1 ] || { echo "usage: $0 <hostname you own>"; exit 2; }
source ../lib/tls-check.sh
SNI=$1 run_suite "$1" 443
