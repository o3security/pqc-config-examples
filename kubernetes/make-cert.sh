#!/usr/bin/env bash
# Creates the pqc-demo namespace and a self-signed ECDSA P-256 TLS secret for "localhost".
set -euo pipefail
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 30 \
  -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost" \
  -keyout "$d/key.pem" -out "$d/cert.pem" 2>/dev/null
kubectl create namespace pqc-demo --dry-run=client -o yaml | kubectl apply -f -
kubectl -n pqc-demo create secret tls demo-tls --cert "$d/cert.pem" --key "$d/key.pem" --dry-run=client -o yaml | kubectl apply -f -
