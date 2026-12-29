# Third-party sources (upstream releases, one local patch)

| Library | Version | Source | Licence | SHA-256 of release archive |
|---|---|---|---|---|
| curl / libcurl | 8.24.0 | https://github.com/curl/curl/releases/tag/curl-8_24_0 | curl (MIT-style), `curl/COPYING` | verified against GitHub release digest |
| Mbed TLS | 3.6.8 (LTS) | https://github.com/Mbed-TLS/mbedtls/releases/tag/mbedtls-3.6.8 | Apache-2.0, `mbedtls/LICENSE` | verified against GitHub release digest |
| nghttp2 | 1.72.0 | https://github.com/nghttp2/nghttp2/releases/tag/v1.72.0 | MIT, `nghttp2/COPYING` | verified against GitHub release digest |
| libssh2 | 1.11.1 | https://libssh2.org/download/libssh2-1.11.1.tar.xz | BSD-3-Clause, `libssh2/COPYING` | 9954cb54c4f548198a7cbebad248bdc87dd64bd26185708a294b2b50771e3769 (GitHub and libssh2.org copies match) |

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
