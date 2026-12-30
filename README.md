# wirelight-natives

Prebuilt **libcurl for Android**, downloaded on demand by the
[Wirelight](https://github.com/abongcher/wirelight) web developer tools app — the same way a game
downloads its resource packs — instead of being bundled in the APK.

| | |
|---|---|
| curl | 8.24.0 — HTTP/1.1, HTTP/2, HTTPS, FTP(S), SFTP, SCP, SMTP(S), IMAP(S), POP3(S), MQTT, WebSockets, TFTP, TELNET, DICT, GOPHER, RTSP, FILE |
| TLS | Mbed TLS 4.1.2 (LTS, with TF-PSA-Crypto 1.1.2); certificates from Android's system store |
| HTTP/2 | nghttp2 1.72.0 |
| SSH | libssh2 1.11.2_DEV, main branch (SFTP, SCP) |
| Compression | zlib (Android system library) |
| ABIs | arm64-v8a, x86_64 · Android 8.0+ (API 26) · 16 KB page aligned |

## Release assets

Each release (tag `curl-<curl version>-<build>`, e.g. `curl-8.24.0-1`) contains:

```text
wirelight-curl-<version>-arm64-v8a.zip
wirelight-curl-<version>-x86_64.zip
manifest.json            version + per-ABI file, size and SHA-256
```

Each zip holds `lib/libcurl.so`, `include/curl/*.h`, `LICENSES/` and `VERSION`.
`libcurl.so` exports the standard libcurl API plus:

* `int wirelight_curl_main(int argc, char **argv)` — the complete, unmodified curl
  command-line tool;
* `const char *wirelight_natives_version(void)` — the release string.

**Integrity.** The app pins the SHA-256 of every asset it accepts at build time and
refuses a download that does not match, so a changed or replaced asset is never loaded.

## Building

Needs the Android SDK with NDK (r28) and CMake 3.22+.

```bash
scripts/build_release.sh      # builds both ABIs, writes dist/*.zip and dist/manifest.json
```

The `src/` folder holds unmodified upstream sources (only `.c`/`.h` files and licences
are kept). `src/*/generated/` contains the Android configuration headers produced by each
project's own CMake; `scripts/regen_configs.sh` regenerates them. Versions, origins and
checksums of the upstream archives are listed in [src/UPSTREAM.md](src/UPSTREAM.md).

## Publishing a release

1. Bump `WIRELIGHT_NATIVES_VERSION` in `CMakeLists.txt`, run `scripts/build_release.sh`.
2. On GitHub: *Releases → Draft a new release*, tag `curl-<version>`, attach the two
   zips and `manifest.json`, publish.
3. Update the pinned version and SHA-256 values in the Wirelight app.

This repository must stay **public**: the app downloads release assets without logging in.

## Licences

curl (curl licence, MIT-style), Mbed TLS (Apache-2.0), nghttp2 (MIT), libssh2
(BSD-3-Clause) — full texts in [LICENSES/](LICENSES). Build scripts and `curl_entry.c`:
Apache-2.0.

## Library packs (`packs-N` releases)

`packs/build_packs.sh` builds optional libraries for programs compiled in Wirelight's C
console: **SQLite** (public domain) and **Lua** (MIT), as `lib<name>.so` + headers + licence,
one zip per library and ABI, plus `packs.json` signed with the same key as the engine
manifest (`scripts/sign_manifest.sh dist-packs/packs.json`). Sources are downloaded from
sqlite.org and lua.org and must match the SHA-256 pinned in the script. The app pins each
zip's SHA-256 (`wirelight.packs` in its `gradle.properties`) and installs them with
`pkg install sqlite` / `pkg install lua`.

## C compiler (`tcc-N` releases)

`compiler/build_compiler.sh` packages the C compiler used by Wirelight's console, so it isn't
inside the APK: `lib/libtcc.so` (TinyCC 0.9.28rc from `src/tinycc`, LGPL-2.1, kept as its own
replaceable library), TCC's headers and runtime-helper sources, the NDK's Bionic + Linux UAPI
headers for that ABI only, the example programs (`compiler/examples`) and the licences. One
zip per ABI plus `compiler.json`, signed like the engine manifest
(`scripts/sign_manifest.sh dist-compiler/compiler.json`). The app pins each zip's SHA-256
(`wirelight.tcc.*` in its `gradle.properties`) and downloads it the first time the console's
C compiler is needed (`pkg install tcc`, or the Download button).

## Python pack (`python-*` releases)

CPython (PSF licence) built with CPython's own Android tooling and repackaged by
`python/build_python.sh` as a downloadable pack for the console; see `python/README.md`.
