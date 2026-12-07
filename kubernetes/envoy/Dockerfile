FROM alpine:3.23 AS cert
RUN apk add --no-cache openssl && mkdir /tls \
 && openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 30 \
      -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost" \
      -keyout /tls/key.pem -out /tls/cert.pem && chmod 644 /tls/key.pem

FROM envoyproxy/envoy:v1.36.13
COPY --from=cert /tls /etc/envoy/tls
COPY envoy.yaml /etc/envoy/envoy.yaml
