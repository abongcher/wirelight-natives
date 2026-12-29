#!/bin/bash
# The C compiler for Wirelight's console, packaged per ABI (roadmap: keep the APK small).
#   dist-compiler/wirelight-tcc-<version>-<abi>.zip
#     lib/libtcc.so          TinyCC (LGPL-2.1) from src/tinycc, as its own replaceable library
#     tcc/include, tcc/lib   TCC's compiler headers and runtime-helper sources (built on the phone)
#     sysroot/include        Bionic + Linux UAPI headers from the NDK, only this ABI's triple
#     examples/              example programs for the console
#     LICENSES/, VERSION
#   dist-compiler/compiler.json (+ .sig via scripts/sign_manifest.sh dist-compiler/compiler.json)
set -euo pipefail
cd "$(dirname "$0")/.."
BUILD=1
TCC_VER=$(cat src/tinycc/VERSION | tr -d '[:space:]')
VERSION="$TCC_VER-$BUILD"; TAG="tcc-$VERSION"
SDK=${ANDROID_HOME:-$HOME/Library/Android/sdk}
NDK=${NDK:-$SDK/ndk/28.0.13004108}
HOST=$(ls "$NDK/toolchains/llvm/prebuilt" | head -1); BIN="$NDK/toolchains/llvm/prebuilt/$HOST/bin"
SYSROOT="$NDK/toolchains/llvm/prebuilt/$HOST/sysroot"
NDK_REV=$(sed -n 's/^Pkg.Revision *= *//p' "$NDK/source.properties")
ABIS=${ABIS:-"arm64-v8a x86_64"}
OUT=dist-compiler; rm -rf "$OUT"; mkdir -p "$OUT"
entries=()
for ABI in $ABIS; do
  case $ABI in
    arm64-v8a) T=aarch64-linux-android26; TRIPLE=aarch64-linux-android; DEF=TCC_TARGET_ARM64;;
    x86_64)    T=x86_64-linux-android26;  TRIPLE=x86_64-linux-android;  DEF=TCC_TARGET_X86_64;;
  esac
  S=build/compiler/$ABI; rm -rf "$S"; mkdir -p "$S/lib" "$S/tcc/lib" "$S/sysroot" "$S/LICENSES"
  "$BIN/clang" --target=$T -shared -fPIC -O2 -fno-strict-aliasing -o "$S/lib/libtcc.so" -Wl,-soname,libtcc.so \
    -Isrc/tcc_config -Isrc/tinycc -DONE_SOURCE=1 -DTARGETOS_ANDROID=1 -DCONFIG_TCC_BACKTRACE=0 -DCONFIG_TCC_BCHECK=0 \
    -DCONFIG_TCC_PREDEFS=1 '-DTCC_LIBTCC1="libtcc1.o"' '-DCONFIG_TCCDIR="/nonexistent"' -D$DEF \
    -Wno-unused-function -Wno-unused-variable -Wno-unused-result -Wno-pointer-sign -Wno-sign-compare \
    -Wno-deprecated-non-prototype -Wno-string-plus-int \
    src/tinycc/libtcc.c -ldl -lm -llog -lz -landroid -Wl,-z,max-page-size=16384
  "$BIN/llvm-strip" --strip-unneeded "$S/lib/libtcc.so"
  cp -R src/tinycc/include "$S/tcc/include"
  for f in libtcc1.c lib-arm64.c stdatomic.c atomic.S builtin.c alloca.S dsohandle.c runmain.c; do cp "src/tinycc/lib/$f" "$S/tcc/lib/"; done
  # Bionic headers: shared ones plus this ABI's triple directory only (no C++ headers).
  rsync -a --exclude 'c++/' --exclude '*-linux-android*/' "$SYSROOT/usr/include/" "$S/sysroot/include/"
  rsync -a "$SYSROOT/usr/include/$TRIPLE/" "$S/sysroot/include/$TRIPLE/"
  cp -R compiler/examples "$S/examples"
  cp src/tinycc/COPYING "$S/LICENSES/tinycc-LGPL-2.1.txt"
  cp "$SYSROOT/NOTICE" "$S/LICENSES/android-ndk-sysroot-NOTICE.txt"
  printf '%s\nTinyCC %s (%s), NDK %s headers\n' "$VERSION" "$TCC_VER" "$(sed -n 's/.*TCC_GITHASH "\(.*\)"/\1/p' src/tcc_config/config.h)" "$NDK_REV" > "$S/VERSION"
  NAME=wirelight-tcc-$VERSION-$ABI.zip
  (cd "$S" && find . -exec touch -t 202601010000 {} + && zip -qrX -9 "$OLDPWD/$OUT/$NAME" .)
  SHA=$(shasum -a 256 "$OUT/$NAME" | cut -d' ' -f1); SIZE=$(stat -f%z "$OUT/$NAME")
  entries+=("    \"$ABI\": {\"file\": \"$NAME\", \"size\": $SIZE, \"sha256\": \"$SHA\"}")
  echo "$NAME  $SIZE bytes  sha256=$SHA"
done
{ echo "{"; echo "  \"version\": \"$VERSION\","; echo "  \"repo\": \"abongcher/wirelight-natives\","; echo "  \"tag\": \"$TAG\","
  echo "  \"assets\": {"; (IFS=$'\n'; echo "${entries[*]}" | sed '$!s/$/,/'); echo "  }"; echo "}"; } > "$OUT/compiler.json"
cat "$OUT/compiler.json"
