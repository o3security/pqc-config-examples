# ingress-nginx

Guide: [How to enable post-quantum TLS on Kubernetes ingress](https://o3.security/academy/enable-post-quantum-tls-kubernetes-ingress)

Apply `values.yaml` with `helm upgrade --install`, then check `nginx -V` and `grep ssl_ecdh_curve /etc/nginx/nginx.conf` in the controller pod. End-to-end test: `../verify.sh`.
