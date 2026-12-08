# Apache httpd: hybrid ML-KEM (X25519MLKEM768)

Guide: [How to enable post-quantum TLS (ML-KEM) in Apache httpd](https://o3.security/academy/enable-post-quantum-tls-apache)

- `pq-tls.conf`: the virtual host. The key exchange setting is `SSLOpenSSLConfCmd Groups X25519MLKEM768:X25519:prime256v1:secp384r1`
- `Dockerfile`, `compose.yaml`: httpd 2.4.71 on Alpine (OpenSSL 3.5) with a throwaway self-signed certificate
- `verify.sh`: builds it, serves on 127.0.0.1:8444 and runs the handshake checks

Needs mod_ssl on OpenSSL 3.5 or newer. On OpenSSL 3.0, `apachectl -t` still says Syntax OK but the server fails to start (AH02407); check the library first.
