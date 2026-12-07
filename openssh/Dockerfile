# OpenSSH 10.2 server (Alpine 3.23). mlkem768x25519-sha256 needs OpenSSH 9.9+; 10.0+ uses it by default.
ARG ALPINE=3.23
FROM alpine:${ALPINE}
RUN apk add --no-cache openssh-server \
 && ssh-keygen -A \
 && adduser -D -s /bin/sh pqtest && passwd -u pqtest 2>/dev/null || true \
 && mkdir -p /home/pqtest/.ssh && chmod 700 /home/pqtest/.ssh \
 && printf 'Include /etc/ssh/sshd_config.d/*.conf\n' > /tmp/inc && cat /tmp/inc /etc/ssh/sshd_config > /tmp/c && mv /tmp/c /etc/ssh/sshd_config
COPY pq-kex.conf /etc/ssh/sshd_config.d/pq-kex.conf
COPY authorized_keys /home/pqtest/.ssh/authorized_keys
RUN chown -R pqtest /home/pqtest/.ssh && chmod 600 /home/pqtest/.ssh/authorized_keys
EXPOSE 22
CMD ["/usr/sbin/sshd", "-D", "-e"]
