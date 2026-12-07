# Kubernetes: ingress-nginx, Envoy, Envoy Gateway

Guide: [How to enable post-quantum TLS on Kubernetes ingress](https://o3.security/academy/enable-post-quantum-tls-kubernetes-ingress)

- `ingress-nginx/values.yaml`: Helm values setting `ssl-ecdh-curve: "X25519MLKEM768:X25519:prime256v1:secp384r1"` (controller image must have OpenSSL 3.5; v1.13.0+ does)
- `ingress-nginx/ingress.yaml`: demo Ingress
- `envoy-gateway/gateway.yaml`, `envoy-gateway/client-traffic-policy.yaml`: Gateway, HTTPRoute and a ClientTrafficPolicy with `tls.ecdhCurves: [X25519MLKEM768, X25519, P-256]`
- `envoy/`: standalone Envoy listener with `ecdh_curves`, its own Dockerfile and `verify.sh` (127.0.0.1:8446)
- `app.yaml`, `make-cert.sh`: demo backend and TLS Secret
- `verify.sh`: creates a throwaway kind cluster, installs ingress-nginx 4.15.1 and Envoy Gateway v1.10.0, checks both through `kubectl port-forward`, then deletes the cluster (about five minutes)

ingress-nginx was retired by the Kubernetes project in March 2026. Envoy 1.40+ offers X25519MLKEM768 by default; 1.33 to 1.39 need `ecdh_curves`; 1.32 rejects the name.
