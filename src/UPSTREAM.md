# Third-party sources (upstream releases, one local patch)

| Library | Version | Source | Licence | SHA-256 of release archive |
|---|---|---|---|---|
| curl / libcurl | 8.24.0 | https://github.com/curl/curl/releases/tag/curl-8_24_0 | curl (MIT-style), `curl/COPYING` | verified against GitHub release digest |
| Mbed TLS | 4.1.2 (LTS, supported to 2029-03) with TF-PSA-Crypto 1.1.2 | https://github.com/Mbed-TLS/mbedtls/releases/tag/mbedtls-4.1.2 | Apache-2.0, `mbedtls/LICENSE`, `mbedtls/tf-psa-crypto/LICENSE` | 392215e5e4846df04e2f4c4516079303bd73edde837d8f3e68fb4d4d7ddf0126 (matches the GitHub release digest). Release archive includes tf-psa-crypto; `programs/`, `tests/`, `framework/` not kept. `src/mbedtls_config/wl_crypto_user_config.h` is ours (threading on, PSA key storage off). Built from engine 8.24.0-4 |
| nghttp2 | 1.72.0 | https://github.com/nghttp2/nghttp2/releases/tag/v1.72.0 | MIT, `nghttp2/COPYING` | verified against GitHub release digest |
| libssh2 | 1.11.2_DEV, main at 2f9e833e (2026-12-29) | https://codeload.github.com/libssh2/libssh2/tar.gz/2f9e833ec463c6d12ca48916b6aada9fb121e140 | BSD-3-Clause, `libssh2/COPYING` | bf59b8e09d754749983e58350411024160f7c47816915b9711a73b76870b7ac7. Includes the PSA Crypto port for Mbed TLS 4.x (a1983fc3, 2026-12-29). No release since 1.11.1 (Oct 2024); main carries the 2026 memory-safety fixes (OOB reads in key/PEM/known-hosts parsing, packet use-after-free, AES-GCM OOB). `src/`, `include/`, `COPYING` only; `generated/libssh2_config.h` is ours. Built from engine 8.24.0-4 |

Only `.c`/`.h` sources and licences are kept. The `generated/` folders hold files produced
by each project's own CMake for Android (NDK 28, API 26) by `tools/build_deps.sh`:
`curl_config.h` (the `CURL_OS` line is replaced by a per-ABI define), nghttp2 `config.h`
and `libssh2_config.h`. (curl's built-in manual, `src/tool_hugehelp.c`, ships in the release.) They were identical
for arm64-v8a and x86_64.

## Local patch

`patches/curl-mbedtls-keylog.diff` (applied to `curl/lib/vtls/mbedtls.c`, marked
`WIRELIGHT PATCH`): curl's mbedTLS backend does not support `SSLKEYLOGFILE`. The patch
opens curl's existing key-log writer in the backend's init and registers an
`mbedtls_ssl_set_export_keys_cb` callback that writes NSS key-log lines
(`CLIENT_RANDOM` for TLS 1.2; the four TLS 1.3 traffic secrets). It does nothing unless
`SSLKEYLOGFILE` is set. Wirelight sets it only when the user turns on
"Record TLS keys" for its own requests.

## TinyCC

`src/tinycc`: tinycc `mob` branch at ec246b34 (0.9.28rc) from https://repo.or.cz/tinycc.git, as
used by Wirelight's console (moved here from the app). `src/tcc_config/config.h` replaces the
configure-generated config.h. Licence: LGPL-2.1 (`src/tinycc/COPYING`), shipped as
`LICENSES/tinycc-LGPL-2.1.txt` in every compiler zip.
