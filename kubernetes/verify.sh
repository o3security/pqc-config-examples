#!/usr/bin/env bash
# End-to-end check in a throwaway kind cluster: ingress-nginx and Envoy Gateway,
# each with the hybrid ML-KEM settings from this folder. Needs docker, kind,
# kubectl, helm and an OpenSSL 3.5+ client. Takes about five minutes.
set -euo pipefail
cd "$(dirname "$0")"
source ../lib/tls-check.sh
CLUSTER=pqc-examples
pids=()
cleanup() { for p in "${pids[@]:-}"; do [ -n "$p" ] && kill "$p" 2>/dev/null || true; done; kind delete cluster --name "$CLUSTER" >/dev/null 2>&1 || true; }
trap cleanup EXIT

kind create cluster --name "$CLUSTER" --wait 120s >/dev/null 2>&1
kubectl config use-context "kind-$CLUSTER" >/dev/null
./make-cert.sh >/dev/null
kubectl apply -f app.yaml >/dev/null

echo "== ingress-nginx"
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx >/dev/null 2>&1 || true
helm repo update ingress-nginx >/dev/null
helm install ingress-nginx ingress-nginx/ingress-nginx --version 4.15.1 \
  -n ingress-nginx --create-namespace -f ingress-nginx/values.yaml \
  --set controller.service.type=ClusterIP --set controller.admissionWebhooks.enabled=false \
  --wait --timeout 5m >/dev/null
kubectl apply -f ingress-nginx/ingress.yaml >/dev/null
kubectl -n pqc-demo rollout status deploy/echo --timeout=120s >/dev/null
kubectl -n ingress-nginx exec deploy/ingress-nginx-controller -- sh -c 'nginx -V 2>&1 | grep -E "nginx version|OpenSSL"; grep ssl_ecdh_curve /etc/nginx/nginx.conf'
kubectl -n ingress-nginx port-forward svc/ingress-nginx-controller 8447:443 >/dev/null 2>&1 & pids+=($!)
sleep 3
run_suite 127.0.0.1 8447

echo; echo "== Envoy Gateway"
helm install eg oci://docker.io/envoyproxy/gateway-helm --version v1.10.0 \
  -n envoy-gateway-system --create-namespace --wait --timeout 5m >/dev/null
kubectl apply -f envoy-gateway/gateway.yaml -f envoy-gateway/client-traffic-policy.yaml >/dev/null
for i in $(seq 1 60); do
  kubectl -n envoy-gateway-system get pod -l gateway.envoyproxy.io/owning-gateway-name=pqc -o name 2>/dev/null | grep -q pod && break; sleep 2
done
kubectl -n envoy-gateway-system wait --for=condition=Ready pod -l gateway.envoyproxy.io/owning-gateway-name=pqc --timeout=180s >/dev/null
sleep 5
svc=$(kubectl -n envoy-gateway-system get svc -l gateway.envoyproxy.io/owning-gateway-name=pqc -o name)
kubectl -n envoy-gateway-system port-forward "$svc" 8448:443 >/dev/null 2>&1 & pids+=($!)
sleep 3
run_suite 127.0.0.1 8448
