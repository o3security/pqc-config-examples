# OpenSSH: mlkem768x25519-sha256

Guide: [How to enable post-quantum key exchange in OpenSSH](https://o3.security/academy/enable-post-quantum-ssh-openssh)

- `pq-kex.conf`: `KexAlgorithms` drop-in for `/etc/ssh/sshd_config.d/`, ML-KEM first, classical methods kept for older clients
- `Dockerfile`, `compose.yaml`: OpenSSH 10.2p1 server on Alpine 3.23 (build arg `ALPINE=3.21` gives 9.9p2)
- `verify.sh`: generates a throwaway key, starts the server on 127.0.0.1:2222 and checks what the local `ssh` client negotiates (needs an OpenSSH 9.9+ client)

In SSH the client's order decides; the server list decides what is allowed.
