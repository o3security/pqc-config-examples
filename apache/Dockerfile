# Apache httpd built against OpenSSL 3.5 (Alpine 3.24 base). Check with: ldd /usr/local/apache2/modules/mod_ssl.so
FROM httpd:2.4.71-alpine
RUN apk add --no-cache openssl \
 && mkdir -p /usr/local/apache2/conf/tls \
 && openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 30 \
      -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost" \
      -keyout /usr/local/apache2/conf/tls/key.pem -out /usr/local/apache2/conf/tls/cert.pem \
 && sed -i \
      -e 's/^#\(LoadModule ssl_module\)/\1/' \
      -e 's/^#\(LoadModule socache_shmcb_module\)/\1/' \
      /usr/local/apache2/conf/httpd.conf \
 && printf 'ServerName localhost\nInclude conf/extra/pq-tls.conf\n' >> /usr/local/apache2/conf/httpd.conf
COPY pq-tls.conf /usr/local/apache2/conf/extra/pq-tls.conf
