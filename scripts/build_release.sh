#!/bin/bash
# Builds libcurl.so for every ABI and packages the release assets:
#   dist/wirelight-curl-<version>-<abi>.zip   lib/libcurl.so, include/curl/*.h, LICENSES/, VERSION
#   dist/manifest.json                        version, per-ABI file name, size and SHA-256
# Usage: scripts/build_release.sh            (NDK and CMake from the Android SDK)
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION=$(sed -n 's/.*WIRELIGHT_NATIVES_VERSION "\([^"]*\)".*/\1/p' CMakeLists.txt | head -1)
SDK=${ANDROID_HOME:-$HOME/Library/Android/sdk}
NDK=${NDK:-$(ls -d "$SDK"/ndk/* | sort -V | tail -1)}
CM=${CMAKE_BIN:-$(ls -d "$SDK"/cmake/*/bin | sort -V | tail -1)}
HOST=$(ls "$NDK/toolchains/llvm/prebuilt" | head -1)
STRIP="$NDK/toolchains/llvm/prebuilt/$HOST/bin/llvm-strip"
ABIS=${ABIS:-"arm64-v8a x86_64"}
rm -rf dist && mkdir -p dist
manifest_entries=()
for ABI in $ABIS; do
  B=build/$ABI
  "$CM/cmake" -S . -B "$B" -G Ninja -DCMAKE_MAKE_PROGRAM="$CM/ninja" \
    -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI="$ABI" -DANDROID_PLATFORM=android-26 -DCMAKE_BUILD_TYPE=Release > "$B.configure.log" 2>&1 \
    || { tail -40 "$B.configure.log"; echo "configure failed for $ABI" >&2; exit 1; }
  "$CM/ninja" -C "$B" curl > "$B.build.log" 2>&1 || { grep -E "error|FAILED" -A4 "$B.build.log" | head -60; echo "build failed for $ABI" >&2; exit 1; }
  STAGE=$B/stage && rm -rf "$STAGE" && mkdir -p "$STAGE/lib" "$STAGE/include"
  cp "$B/libcurl.so" "$STAGE/lib/" && "$STRIP" --strip-unneeded "$STAGE/lib/libcurl.so"
  cp -R src/curl/include/curl "$STAGE/include/"
  cp -R LICENSES "$STAGE/" && echo "$VERSION" > "$STAGE/VERSION"
  NAME=wirelight-curl-$VERSION-$ABI.zip
  (cd "$STAGE" && find . -exec touch -t 202601010000 {} + && zip -qrX "../../../dist/$NAME" .)
  SHA=$(shasum -a 256 "dist/$NAME" | cut -d' ' -f1); SIZE=$(stat -f%z "dist/$NAME" 2>/dev/null || stat -c%s "dist/$NAME")
  manifest_entries+=("    \"$ABI\": {\"file\": \"$NAME\", \"size\": $SIZE, \"sha256\": \"$SHA\"}")
  echo "$ABI  $NAME  $SIZE bytes  sha256=$SHA"
done
MIN_APP=${MIN_APP:-2}
{ echo "{"; echo "  \"version\": \"$VERSION\","; echo "  \"repo\": \"abongcher/wirelight-natives\","; echo "  \"tag\": \"curl-$VERSION\","
  echo "  \"minApp\": $MIN_APP,"; echo "  \"assets\": {"
  (IFS=$'\n'; echo "${manifest_entries[*]}" | sed '$!s/$/,/'); echo "  }"; echo "}"; } > dist/manifest.json
cat dist/manifest.json
scripts/sbom.sh > dist/sbom.cdx.json
echo "Next: scripts/sign_manifest.sh (macOS Keychain) before publishing."
