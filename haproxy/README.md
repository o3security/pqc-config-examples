# HAProxy: hybrid ML-KEM (X25519MLKEM768)

Guide: [How to enable post-quantum TLS (ML-KEM) in HAProxy](https://o3.security/academy/enable-post-quantum-tls-haproxy)

- `haproxy.cfg`: `ssl-default-bind-curves X25519MLKEM768:X25519:P-256:P-384` in `global` (per-bind `curves` alternative in a comment)
- `Dockerfile`, `compose.yaml`: HAProxy 3.2 LTS on Alpine (OpenSSL 3.5)
- `verify.sh`: builds it, serves on 127.0.0.1:8445 and runs the handshake checks

For back-end TLS, `ssl-default-server-curves` takes the same list. Needs `haproxy -vv` to show "Running on SSL library version : OpenSSL 3.5" or newer.
