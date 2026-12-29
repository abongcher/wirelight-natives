#!/bin/bash
# Signs dist/manifest.json (or the file given, e.g. dist-packs/packs.json) with the natives signing key (ECDSA P-256, SHA-256).
# The private key lives only in the macOS Keychain (service "wirelight-natives-signing");
# it is copied to a private temp directory for the openssl call and removed right after.
# Output: dist/manifest.json.sig (DER ECDSA signature), verified before exit.
set -euo pipefail
cd "$(dirname "$0")/.."
M=${1:-dist/manifest.json}   # or dist-packs/packs.json
T=$(mktemp -d); chmod 700 "$T"; trap 'rm -rf "$T"' EXIT
security find-generic-password -s wirelight-natives-signing -a abongcher -w | base64 -D > "$T/k.pem"
/usr/bin/openssl dgst -sha256 -sign "$T/k.pem" -out "$M.sig" "$M"
/usr/bin/openssl ec -in "$T/k.pem" -pubout -out "$T/pub.pem" 2>/dev/null
/usr/bin/openssl dgst -sha256 -verify "$T/pub.pem" -signature "$M.sig" "$M"
echo "public key (base64 DER, goes in Wirelight's gradle.properties):"
/usr/bin/openssl ec -in "$T/k.pem" -pubout -outform DER 2>/dev/null | base64
