#!/usr/bin/env bash
# usage: pki_leaf.sh <CN> <SAN> <days> <outdir>  -> <outdir>/tls.key, tls.crt
set -euo pipefail
cn=$1; san=$2; days=$3; outdir=$4
here="$(cd "$(dirname "$0")" && pwd)"
umask 077; mkdir -p "$outdir"
openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out "$outdir/tls.key"
openssl req -new -key "$outdir/tls.key" -subj "/CN=$cn" -out "$outdir/tls.csr"
"$here/pki_sign.sh" leaf "$outdir/tls.csr" "$outdir/tls.crt" "$days" "$san"
rm -f "$outdir/tls.csr"; chmod 644 "$outdir/tls.crt"
