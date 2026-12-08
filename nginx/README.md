# nginx: hybrid ML-KEM (X25519MLKEM768)

Guide: [How to enable post-quantum TLS (ML-KEM) in nginx](https://o3.security/academy/enable-post-quantum-tls-nginx)

- `pq-tls.conf`: the server block. The key exchange setting is `ssl_ecdh_curve X25519MLKEM768:X25519:prime256v1:secp384r1;`
- `Dockerfile`, `compose.yaml`: nginx 1.31.10 on Alpine (OpenSSL 3.5) with a throwaway self-signed certificate
- `verify.sh`: builds it, serves on 127.0.0.1:8443 and checks the hybrid, a classical-only client and a TLS 1.2 client

Needs nginx linked against OpenSSL 3.5 or newer (`nginx -V`). Tested 2026-12-08 with nginx 1.31.10 and 1.28.3.
