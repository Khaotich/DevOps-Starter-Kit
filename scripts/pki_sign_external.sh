#!/usr/bin/env bash
# Terraform "external" data source wrapper for pki_sign.sh (offline Root CA).
# stdin : {"csr": "...", "days": "1825", "profile": "intermediate"}
# stdout: {"certificate": "-----BEGIN CERTIFICATE-----..."}
# Result is cached by sha256(profile|days|csr), so repeated `plan`s are stable
# (a fresh signature has a random serial and would show a diff every time).
set -euo pipefail
: "${PKI_ROOT_PASS:?export PKI_ROOT_PASS first}"
here="$(cd "$(dirname "$0")" && pwd)"
query="$(cat)"
field() { python3 -c 'import json,sys; print(json.loads(sys.argv[1])[sys.argv[2]])' "$query" "$1"; }
csr="$(field csr)"; days="$(field days)"; profile="$(field profile)"

cache="${PKI_CACHE_DIR:-$HOME/.pki/cache}"
umask 077; mkdir -p "$cache"
key="$(printf '%s|%s|%s' "$profile" "$days" "$csr" | sha256sum | cut -d' ' -f1)"

if [ ! -s "$cache/$key.crt" ]; then
  tmp="$(mktemp -d /dev/shm/pkiext.XXXXXX)"; trap 'rm -rf "$tmp"' EXIT
  printf '%s\n' "$csr" > "$tmp/in.csr"
  bash "$here/pki_sign.sh" "$profile" "$tmp/in.csr" "$tmp/out.crt" "$days" >&2
  cp "$tmp/out.crt" "$cache/$key.crt"
fi
python3 -c 'import json,sys; print(json.dumps({"certificate": open(sys.argv[1]).read()}))' "$cache/$key.crt"