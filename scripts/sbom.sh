#!/bin/bash
# CycloneDX 1.5 SBOM for the bundled libraries, from the versions in the source tree.
set -euo pipefail
cd "$(dirname "$0")/.."
ver() { sed -n "s/.*$2 *\"\([^\"]*\)\".*/\1/p" "$1" | head -1; }
CURL=$(ver src/curl/include/curl/curlver.h LIBCURL_VERSION)
MBED=$(ver src/mbedtls/include/mbedtls/build_info.h MBEDTLS_VERSION_STRING)
PSA=$(ver src/mbedtls/tf-psa-crypto/include/tf-psa-crypto/build_info.h TF_PSA_CRYPTO_VERSION_STRING)
NGH=$(sed -n 's/.*NGHTTP2_VERSION "\([^"]*\)".*/\1/p' $(find src/nghttp2 -name nghttp2ver.h* | head -1) | head -1)
SSH=$(ver src/libssh2/include/libssh2.h LIBSSH2_VERSION)
NAT=$(sed -n 's/.*WIRELIGHT_NATIVES_VERSION "\([^"]*\)".*/\1/p' CMakeLists.txt | head -1)
comp() { printf '{"type":"library","name":"%s","version":"%s","purl":"%s","licenses":[{"license":{"id":"%s"}}]}' "$1" "$2" "$3" "$4"; }
cat <<JSON
{
  "bomFormat": "CycloneDX", "specVersion": "1.5", "version": 1,
  "metadata": {"component": {"type": "library", "name": "wirelight-natives", "version": "$NAT"}},
  "components": [
    $(comp curl "$CURL" "pkg:github/curl/curl@curl-${CURL//./_}" curl),
    $(comp mbedtls "$MBED" "pkg:github/Mbed-TLS/mbedtls@mbedtls-$MBED" Apache-2.0),
    $(comp tf-psa-crypto "$PSA" "pkg:github/Mbed-TLS/TF-PSA-Crypto@tf-psa-crypto-$PSA" Apache-2.0),
    $(comp nghttp2 "$NGH" "pkg:github/nghttp2/nghttp2@v$NGH" MIT),
    $(comp libssh2 "$SSH" "pkg:github/libssh2/libssh2@$( [ -f src/libssh2/COMMIT ] && cat src/libssh2/COMMIT || echo "libssh2-$SSH")" BSD-3-Clause)
  ]
}
JSON
