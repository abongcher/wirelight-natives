#!/bin/bash
# Regenerates the Android config headers in src/*/generated with the upstream CMake builds.
# Usage: scripts/regen_configs.sh <abi> <dir with extracted release archives> <build dir>


# Builds mbedTLS, nghttp2, libssh2 and curl for one ABI with the upstream CMake files,
# only to (1) generate curl_config.h / libssh2_config.h for Android and (2) smoke-test.
set -euo pipefail
ABI=$1; SRC=$2; OUT=$3
NDK=${NDK:-$HOME/Library/Android/sdk/ndk/28.0.13004108}
CM=${CM:-$HOME/Library/Android/sdk/cmake/3.22.1/bin}
P=$OUT/prefix-$ABI
COMMON=(-G Ninja -DCMAKE_MAKE_PROGRAM=$CM/ninja -DCMAKE_TOOLCHAIN_FILE=$NDK/build/cmake/android.toolchain.cmake
        -DANDROID_ABI=$ABI -DANDROID_PLATFORM=android-26 -DCMAKE_BUILD_TYPE=Release -DCMAKE_EXPORT_COMPILE_COMMANDS=ON -DCMAKE_INSTALL_PREFIX=$P)
MB=(-DMBEDTLS_INCLUDE_DIR=$P/include -DMBEDTLS_LIBRARY=$P/lib/libmbedtls.a -DMBEDX509_LIBRARY=$P/lib/libmbedx509.a -DMBEDCRYPTO_LIBRARY=$P/lib/libmbedcrypto.a)
b() { local name=$1 dir=$2; shift 2; mkdir -p $OUT/$name-$ABI; (cd $OUT/$name-$ABI && $CM/cmake "${COMMON[@]}" "$@" $dir >cfg.log 2>&1 || { tail -30 cfg.log; exit 1; }); }
b mbedtls $SRC/mbedtls-3.6.8 -DENABLE_TESTING=OFF -DENABLE_PROGRAMS=OFF -DMBEDTLS_FATAL_WARNINGS=OFF
$CM/ninja -C $OUT/mbedtls-$ABI install >/dev/null
b nghttp2 $SRC/nghttp2-1.72.0 -DENABLE_LIB_ONLY=ON -DBUILD_STATIC_LIBS=ON -DBUILD_SHARED_LIBS=OFF -DBUILD_TESTING=OFF
$CM/ninja -C $OUT/nghttp2-$ABI install >/dev/null
b libssh2 $SRC/libssh2-1.11.1 -DCRYPTO_BACKEND=mbedTLS "${MB[@]}" -DBUILD_SHARED_LIBS=OFF -DBUILD_STATIC_LIBS=ON -DBUILD_EXAMPLES=OFF -DBUILD_TESTING=OFF -DENABLE_ZLIB_COMPRESSION=ON
$CM/ninja -C $OUT/libssh2-$ABI install >/dev/null
b curl $SRC/curl-8.24.0 -DCURL_USE_MBEDTLS=ON -DCURL_USE_OPENSSL=OFF "${MB[@]}" \
  -DUSE_NGHTTP2=ON -DNGHTTP2_INCLUDE_DIR=$P/include -DNGHTTP2_LIBRARY=$P/lib/libnghttp2.a \
  -DCURL_USE_LIBSSH2=ON -DLIBSSH2_INCLUDE_DIR=$P/include -DLIBSSH2_LIBRARY=$P/lib/libssh2.a \
  -DCURL_ZLIB=ON -DCURL_BROTLI=OFF -DCURL_ZSTD=OFF -DUSE_LIBIDN2=OFF -DCURL_USE_LIBPSL=OFF -DCURL_USE_GSSAPI=OFF \
  -DENABLE_ARES=OFF -DCURL_USE_PKGCONFIG=OFF -DCURL_CA_PATH=/system/etc/security/cacerts -DCURL_CA_BUNDLE=none \
  -DBUILD_SHARED_LIBS=OFF -DBUILD_STATIC_LIBS=ON -DBUILD_CURL_EXE=ON -DBUILD_TESTING=OFF -DBUILD_LIBCURL_DOCS=OFF \
  -DBUILD_MISC_DOCS=OFF -DENABLE_CURL_MANUAL=ON -DCURL_DISABLE_INSTALL=ON
grep -E "^-- (Protocols|Features|Enabled SSL)" $OUT/curl-$ABI/cfg.log
$CM/ninja -C $OUT/curl-$ABI curl >/dev/null && ls -la $OUT/curl-$ABI/src/curl
