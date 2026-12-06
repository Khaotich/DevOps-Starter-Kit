#!/usr/bin/env bash
# usage: pki_sign.sh intermediate|leaf <csr> <out.crt> <days> [SAN]   (export PKI_ROOT_PASS)
set -euo pipefail
: "${PKI_ROOT_PASS:?export PKI_ROOT_PASS first}"
ROOT_KEY="${PKI_ROOT_KEY:-$HOME/.pki/lab-root.key}"
ROOT_CRT="$(cd "$(dirname "$0")/.." && pwd)/pki/root.crt"
profile=$1; csr=$2; out=$3; days=$4; san=${5:-}
ext=$(mktemp); trap 'rm -f "$ext"' EXIT
case "$profile" in
  intermediate) printf 'basicConstraints=critical,CA:TRUE,pathlen:0\nkeyUsage=critical,keyCertSign,cRLSign\nsubjectKeyIdentifier=hash\nauthorityKeyIdentifier=keyid\n' >"$ext" ;;
  leaf) printf 'basicConstraints=critical,CA:FALSE\nkeyUsage=critical,digitalSignature\nextendedKeyUsage=serverAuth,clientAuth\nsubjectAltName=%s\n' "$san" >"$ext" ;;
  *) echo "unknown profile: $profile" >&2; exit 1 ;;
esac
openssl x509 -req -in "$csr" -CA "$ROOT_CRT" -CAkey "$ROOT_KEY" -passin env:PKI_ROOT_PASS \
  -set_serial "0x$(openssl rand -hex 16)" -days "$days" -sha384 -extfile "$ext" -out "$out"
