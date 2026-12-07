# nginx built against OpenSSL 3.5 (Alpine 3.24 base). Check with: nginx -V
FROM nginx:1.31.10-alpine
RUN apk add --no-cache openssl \
 && mkdir -p /etc/nginx/tls \
 && openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 30 \
      -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost" \
      -keyout /etc/nginx/tls/key.pem -out /etc/nginx/tls/cert.pem
COPY pq-tls.conf /etc/nginx/conf.d/default.conf
