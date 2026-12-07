# pqc-config-examples

Tested configurations for turning on hybrid post-quantum key exchange (ML-KEM) on common servers, proxies and load balancers. Each folder holds the config, a Dockerfile or manifests to reproduce it, and a `verify.sh` that runs the handshake checks against a local copy.

Every TLS `verify.sh` checks four things: a client offering only `X25519MLKEM768` gets it, a browser-like client (hybrid first, then classical) gets the hybrid, a classical-only client still connects, and a TLS 1.2 client still connects.

> **Draft note:** the guide links below point to `https://o3.security/academy/<slug>`. They are placeholders until the guides are published.

| Platform | Min version | Config | Verified on |
|---|---|---|---|
| [nginx](https://o3.security/academy/enable-post-quantum-tls-nginx) | nginx linked against OpenSSL 3.5 | [`nginx/pq-tls.conf`](nginx/pq-tls.conf) | 2026-12-08 (nginx 1.31.10 and 1.28.3, OpenSSL 3.5) |
| [Apache httpd](https://o3.security/academy/enable-post-quantum-tls-apache) | Apache 2.4 with mod_ssl on OpenSSL 3.5 | [`apache/pq-tls.conf`](apache/pq-tls.conf) | 2026-12-08 (httpd 2.4.71, OpenSSL 3.5.10) |
| [HAProxy](https://o3.security/academy/enable-post-quantum-tls-haproxy) | HAProxy on OpenSSL 3.5 | [`haproxy/haproxy.cfg`](haproxy/haproxy.cfg) | 2026-12-08 (3.2.28 LTS and 3.5.0, OpenSSL 3.5) |
| [AWS ALB / NLB / CloudFront](https://o3.security/academy/enable-post-quantum-tls-aws-load-balancer-cloudfront) | `ELBSecurityPolicy-*-PQ-2025-09` policies; CloudFront on by default (TLS 1.3) | [`aws/`](aws/) | Not tested on AWS; from AWS docs read 2026-12-08 |
| [ingress-nginx](https://o3.security/academy/enable-post-quantum-tls-kubernetes-ingress) | controller image with OpenSSL 3.5 (v1.13.0+) | [`kubernetes/ingress-nginx/values.yaml`](kubernetes/ingress-nginx/values.yaml) | 2026-12-08 (chart 4.15.1, controller v1.15.1, kind) |
| [Envoy / Envoy Gateway](https://o3.security/academy/enable-post-quantum-tls-kubernetes-ingress) | Envoy 1.33 with `ecdh_curves`; default from Envoy 1.40 | [`kubernetes/envoy/envoy.yaml`](kubernetes/envoy/envoy.yaml), [`kubernetes/envoy-gateway/client-traffic-policy.yaml`](kubernetes/envoy-gateway/client-traffic-policy.yaml) | 2026-12-08 (Envoy 1.32 to 1.40, Envoy Gateway v1.10.0, kind) |
| [OpenSSH](https://o3.security/academy/enable-post-quantum-ssh-openssh) | OpenSSH 9.9 (`mlkem768x25519-sha256`); default from 10.0 | [`openssh/pq-kex.conf`](openssh/pq-kex.conf) | 2026-12-08 (server 10.2p1 and 9.9p2, clients 10.2p1 and 9.9p2) |

## Running the checks

You need Docker and an OpenSSL 3.5+ client. macOS ships LibreSSL as `openssl`, which can't offer ML-KEM; install Homebrew's `openssl@3` or point `OPENSSL=` at a 3.5+ binary.

```bash
./nginx/verify.sh
./apache/verify.sh
./haproxy/verify.sh
./kubernetes/envoy/verify.sh
./openssh/verify.sh          # needs an OpenSSH 9.9+ ssh client
./kubernetes/verify.sh       # also needs kind, kubectl and helm; about five minutes
./aws/verify.sh app.example.com   # read-only, against a hostname you own
```

Everything binds to 127.0.0.1 and uses throwaway self-signed certificates generated at build time. No keys are committed.

## What these settings do and don't do

They turn on hybrid key exchange for TLS 1.3 (and SSH), which protects recorded traffic against later decryption by a quantum computer ("harvest now, decrypt later"). They don't change certificates or signatures, which stay RSA or ECDSA because no browser-trusted public CA issues post-quantum certificates yet, and they don't make any system compliant with a regulation on their own. To check a public site, use the [PQC readiness checker](https://o3.security/tools/pqc-readiness-checker).

## The rest of the list

Each folder here is an afternoon's work. The harder job is finding every other place your organisation still relies on RSA and elliptic curves: load balancers, HSMs, Java services, vendor appliances, partner links. O3 Security builds that inventory as a cryptographic bill of materials (CBOM) across code, cloud and network.

Already live at top banks and fintechs across India and the US.

**[Request a PQC posture evaluation](https://o3.security/book-demo)**
