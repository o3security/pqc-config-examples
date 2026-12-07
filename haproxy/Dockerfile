# HAProxy 3.2 LTS built against OpenSSL 3.5 (Alpine base). Check with: haproxy -vv | grep -i "SSL library"
FROM haproxy:3.2-alpine
USER root
RUN apk add --no-cache openssl \
 && mkdir -p /usr/local/etc/haproxy/tls \
 && openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 30 \
      -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost" \
      -keyout /tmp/key.pem -out /tmp/cert.pem \
 && cat /tmp/cert.pem /tmp/key.pem > /usr/local/etc/haproxy/tls/site.pem && rm /tmp/key.pem /tmp/cert.pem \
 && chown -R haproxy /usr/local/etc/haproxy/tls
USER haproxy
COPY haproxy.cfg /usr/local/etc/haproxy/haproxy.cfg
