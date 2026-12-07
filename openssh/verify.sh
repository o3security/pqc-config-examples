#!/usr/bin/env bash
# Builds an OpenSSH server on 127.0.0.1:2222 and checks which key exchange a
# local ssh client negotiates. Needs an OpenSSH 9.9+ client on this machine.
set -euo pipefail
cd "$(dirname "$0")"
work=$(mktemp -d); trap 'docker compose down >/dev/null 2>&1; rm -rf "$work"; rm -f authorized_keys' EXIT
ssh-keygen -q -t ed25519 -N '' -f "$work/id" -C pqc-test
cp "$work/id.pub" authorized_keys
docker compose up -d --build >/dev/null 2>&1
sleep 2
echo "server: $(docker compose exec -T sshd sh -c 'sshd -V 2>&1')"
echo "client: $(ssh -V 2>&1)"
ssh -Q kex | grep -q '^mlkem768x25519-sha256$' || { echo "FAIL: this ssh client has no mlkem768x25519-sha256 (need OpenSSH 9.9+)"; exit 1; }
opts=(-F /dev/null -p 2222 -i "$work/id" -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null)
echo "server allows: $(docker compose exec -T sshd sshd -T | grep -i '^kexalgorithms')"
fails=0
echo "1) default client settings"
out=$(ssh -vv "${opts[@]}" pqtest@127.0.0.1 true 2>&1 | grep 'kex: algorithm:' || true); echo "   $out"
grep -q 'mlkem768x25519-sha256' <<<"$out" && echo "  PASS" || { echo "  FAIL"; fails=$((fails+1)); }
echo "2) client forced to mlkem768x25519-sha256"
out=$(ssh -vv "${opts[@]}" -o KexAlgorithms=mlkem768x25519-sha256 pqtest@127.0.0.1 'echo login-ok' 2>&1 | grep -E 'kex: algorithm:|login-ok' || true); echo "   ${out//$'\n'/ | }"
grep -q 'login-ok' <<<"$out" && echo "  PASS" || { echo "  FAIL"; fails=$((fails+1)); }
echo "3) old-style client offering only curve25519-sha256: must still connect"
out=$(ssh -vv "${opts[@]}" -o KexAlgorithms=curve25519-sha256 pqtest@127.0.0.1 'echo login-ok' 2>&1 | grep -E 'kex: algorithm:|login-ok|WARNING|post-quantum' || true); echo "   ${out//$'\n'/ | }"
grep -q 'login-ok' <<<"$out" && echo "  PASS" || { echo "  FAIL"; fails=$((fails+1)); }
[ "$fails" -eq 0 ] && echo "RESULT: PASS" || { echo "RESULT: FAIL ($fails)"; exit 1; }
