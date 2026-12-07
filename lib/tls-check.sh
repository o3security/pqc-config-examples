#!/usr/bin/env bash
# Shared TLS checks used by each platform's verify.sh.
#
# Needs an OpenSSL 3.5+ client. Set OPENSSL=/path/to/openssl to pick one;
# otherwise we try `openssl` on PATH and common Homebrew locations. macOS
# ships LibreSSL as /usr/bin/openssl, which cannot offer ML-KEM groups.
set -euo pipefail

find_openssl() {
  local c
  for c in "${OPENSSL:-}" openssl /opt/homebrew/opt/openssl@3/bin/openssl /usr/local/opt/openssl@3/bin/openssl; do
    [ -n "$c" ] || continue
    command -v "$c" >/dev/null 2>&1 || continue
    if "$c" version 2>/dev/null | awk '{split($2,v,"."); exit !($1=="OpenSSL" && (v[1]>3 || (v[1]==3 && v[2]>=5)))}'; then
      echo "$c"; return 0
    fi
  done
  echo "error: need an OpenSSL 3.5+ client (set OPENSSL=...)" >&2
  return 1
}

# handshake HOST PORT GROUPS -> prints the negotiated group line and protocol
handshake() {
  local host=$1 port=$2 groups=$3 ossl
  ossl=$(find_openssl)
  "$ossl" s_client -connect "$host:$port" -servername "${SNI:-localhost}" -groups "$groups" \
    -brief </dev/null 2>&1 | grep -E 'Protocol version|Negotiated TLS1.3 group|Peer Temp Key|alert|handshake failure|connect:errno' || true
}

# expect_group HOST PORT OFFERED EXPECTED
expect_group() {
  local host=$1 port=$2 offered=$3 expected=$4 out
  out=$(handshake "$host" "$port" "$offered")
  echo "offer ${offered} -> ${out//$'\n'/ | }"
  if grep -q "group: ${expected}\$" <<<"$out" || grep -q "Peer Temp Key: ${expected}," <<<"$out"; then
    echo "  PASS (negotiated ${expected})"
  else
    echo "  FAIL (expected ${expected})"; return 1
  fi
}

# run_suite HOST PORT: the four checks every TLS example in this repo must pass.
run_suite() {
  local host=$1 port=$2 ossl fails=0
  ossl=$(find_openssl)
  echo "client: $("$ossl" version)"
  echo "target: $host:$port"
  echo "1) client offers only X25519MLKEM768"
  expect_group "$host" "$port" X25519MLKEM768 X25519MLKEM768 || fails=$((fails+1))
  echo "2) client offers hybrid first, then classical (what current browsers do)"
  expect_group "$host" "$port" X25519MLKEM768:X25519:P-256 X25519MLKEM768 || fails=$((fails+1))
  echo "3) old client offers only classical groups: must still connect"
  expect_group "$host" "$port" X25519:P-256 X25519 || fails=$((fails+1))
  echo "4) TLS 1.2 client: must still connect, classical only"
  local t12
  t12=$("$ossl" s_client -connect "$host:$port" -servername "${SNI:-localhost}" -tls1_2 -brief </dev/null 2>&1 \
        | grep -E 'Protocol version|Peer Temp Key' || true)
  echo "   ${t12//$'\n'/ | }"
  if grep -q 'TLSv1.2' <<<"$t12"; then echo "  PASS"; else echo "  FAIL (TLS 1.2 handshake failed)"; fails=$((fails+1)); fi
  echo
  if [ "$fails" -eq 0 ]; then echo "RESULT: PASS"; else echo "RESULT: FAIL ($fails check(s))"; return 1; fi
}
