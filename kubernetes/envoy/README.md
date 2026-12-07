# Standalone Envoy: hybrid ML-KEM

Guide: [How to enable post-quantum TLS on Kubernetes ingress](https://o3.security/academy/enable-post-quantum-tls-kubernetes-ingress)

`envoy.yaml` sets `ecdh_curves: ["X25519MLKEM768", "X25519", "P-256"]` on a downstream TLS context. `verify.sh` runs Envoy 1.36.13 on 127.0.0.1:8446 and checks the handshake. BoringSSL names: `P-256`, not `prime256v1`.
