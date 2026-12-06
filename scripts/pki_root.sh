#!/usr/bin/env bash
set -euo pipefail
KEY_DIR="${PKI_KEY_DIR:-$HOME/.pki}"
PKI_DIR="$(cd "$(dirname "$0")/.." && pwd)/pki"
mkdir -p "$PKI_DIR"
[ -f "$PKI_DIR/root.crt" ] && { echo "root.crt already exists - refusing to overwrite"; exit 1; }
umask 077; mkdir -p "$KEY_DIR"
openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-384 -aes-256-cbc -out "$KEY_DIR/lab-root.key"
openssl req -x509 -new -key "$KEY_DIR/lab-root.key" -sha384 -days 3650 \
  -subj "/O=DevOps Starter Kit/CN=Lab Root CA" \
  -addext "basicConstraints=critical,CA:TRUE,pathlen:1" \
  -addext "keyUsage=critical,keyCertSign,cRLSign" \
  -addext "subjectKeyIdentifier=hash" \
  -out "$PKI_DIR/root.crt"
chmod 644 "$PKI_DIR/root.crt"
echo "Commit pki/root.crt. Back up $KEY_DIR/lab-root.key (NEVER commit)."
