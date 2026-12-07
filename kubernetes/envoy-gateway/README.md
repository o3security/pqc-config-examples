# Envoy Gateway

Guide: [How to enable post-quantum TLS on Kubernetes ingress](https://o3.security/academy/enable-post-quantum-tls-kubernetes-ingress)

`client-traffic-policy.yaml` targets the Gateway in `gateway.yaml`. Test with `-servername` set to the listener hostname, or Envoy closes the connection before any handshake. End-to-end test: `../verify.sh`.
