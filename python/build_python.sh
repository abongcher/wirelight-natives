#!/bin/bash
# Python pack for Wirelight's console: CPython built with CPython's own Android tooling
# (Platforms/Android in the CPython source; see python/README.md), repackaged per ABI:
#   dist-python/wirelight-python-<version>-<abi>.zip
#     lib/libpython3.X.so + the libraries it and its extension modules need
#     lib/preload.txt          load order for those libraries (dlopen by absolute path)
#     lib/libwlpython.so       launcher (python/wlpython.c) built against this Python's headers
#     lib/python3X.zip         standard library (.py + precompiled .pyc), imported from the zip
#     lib/python3.X/lib-dynload/  extension modules (.so)
#     bin/python3              placeholder used as sys.executable
#     LICENSES/, VERSION
#   dist-python/python.json (+ .sig via scripts/sign_manifest.sh dist-python/python.json)
# Usage: PY_SRC=~/wl-build/python/Python-3.15.3 python/build_python.sh
set -euo pipefail
cd "$(dirname "$0")/.."
PY_SRC=${PY_SRC:?set PY_SRC to the built CPython source tree}
BUILD=1
PYVER=$(sed -n 's/^#define PY_VERSION[[:space:]]*"\([^"]*\)".*/\1/p' "$PY_SRC/Include/patchlevel.h")
XY=$(echo "$PYVER" | cut -d. -f1-2); XYN=${XY/./}
VERSION="$PYVER-$BUILD"
SDK=${ANDROID_HOME:-$HOME/Library/Android/sdk}
NDK=$SDK/ndk/$(sed -n "s/^ndk_version=\([0-9.]*\).*/\1/p" "$PY_SRC/Platforms/Android/android-env.sh")   # same NDK as the CPython build
BIN="$NDK/toolchains/llvm/prebuilt/$(ls "$NDK/toolchains/llvm/prebuilt" | head -1)/bin"
BUILDPY=$(for p in "$PY_SRC"/cross-build/build/python.exe "$PY_SRC"/cross-build/build/python; do [ -x "$p" ] && [ -f "$p" ] && { echo "$p"; break; }; done)
OUT=dist-python; mkdir -p "$OUT"; rm -f "$OUT"/*
entries=()
for HOST in ${HOSTS:-aarch64-linux-android x86_64-linux-android}; do
  case $HOST in aarch64-*) ABI=arm64-v8a;; x86_64-*) ABI=x86_64;; esac
  PREFIX="$PY_SRC/cross-build/$HOST/prefix"
  [ -d "$PREFIX" ] || { echo "skip $HOST: $PREFIX not built"; continue; }
  S=build/python/$ABI; rm -rf "$S"; mkdir -p "$S/lib" "$S/bin" "$S/LICENSES"

  # 1. libpython + the prefix's own libraries that something needs (by DT_NEEDED)
  cp "$PREFIX/lib/libpython$XY.so" "$S/lib/"
  cp -R "$PREFIX/lib/python$XY" "$S/lib/stdlib"
  needed() { "$BIN/llvm-readelf" -dW "$@" 2>/dev/null | sed -n 's/.*(NEEDED).*\[\(.*\)\]/\1/p' | sort -u; }
  deps=""; todo="libpython$XY.so $(cd "$S/lib/stdlib/lib-dynload" && ls *.so)"
  for f in $(needed "$S/lib/libpython$XY.so" "$S"/lib/stdlib/lib-dynload/*.so); do
    [ -f "$PREFIX/lib/$f" ] && [ "$f" != "libpython$XY.so" ] && deps="$deps $f"
  done
  # transitive deps among the prefix libraries, then a dependency-first order
  order=""; visit() { local l=$1; case " $order " in *" $l "*) return;; esac
    for d in $(needed "$PREFIX/lib/$l"); do [ -f "$PREFIX/lib/$d" ] && [ "$d" != "$l" ] && visit "$d"; done; order="$order $l"; }
  for d in $deps; do visit "$d"; done
  for l in $order; do cp "$PREFIX/lib/$l" "$S/lib/"; done
  printf '%s\n' $order "libpython$XY.so" > "$S/lib/preload.txt"

  # 2. launcher, built against this Python's headers
  "$BIN/clang" --target=${HOST}24 -shared -fPIC -O2 -o "$S/lib/libwlpython.so" python/wlpython.c \
    -I"$PREFIX/include/python$XY" -L"$S/lib" -lpython$XY -Wl,-soname,libwlpython.so -Wl,-z,max-page-size=16384

  # 3. standard library: drop what a phone console can't use, precompile, zip
  ST="$S/lib/stdlib"
  rm -rf "$ST"/test "$ST"/idlelib "$ST"/tkinter "$ST"/turtledemo "$ST"/turtle.py "$ST"/ensurepip \
         "$ST"/pydoc_data "$ST"/config-$XY* "$ST"/site-packages "$ST"/__phello__ "$ST"/venv/scripts/nt
  find "$ST" -name __pycache__ -type d -prune -exec rm -rf {} +
  find "$ST" -path "$ST/lib-dynload" -prune -o -type d \( -name tests -o -name test \) -prune -exec rm -rf {} +
  mkdir -p "$S/lib/python$XY"; mv "$ST/lib-dynload" "$S/lib/python$XY/lib-dynload"
  "$BUILDPY" -m compileall -q -b -j 0 --invalidation-mode unchecked-hash "$ST" >/dev/null
  (cd "$ST" && find . -exec touch -t 202601010000 {} + && find . -type f | LC_ALL=C sort | sed 's|^\./||' | zip -qX -9 "../python$XYN.zip" -@)
  rm -rf "$ST"
  for so in "$S"/lib/*.so "$S"/lib/python$XY/lib-dynload/*.so; do "$BIN/llvm-strip" --strip-unneeded "$so"; done
  printf 'Wirelight embedded Python %s; run it with the console commands python / python3.\n' "$PYVER" > "$S/bin/python3"

  # 4. licences
  cp "$PY_SRC/LICENSE" "$S/LICENSES/Python-PSF-2.0.txt"
  for d in "$PY_SRC"/cross-build/$HOST/prefix/share/doc/* "$PY_SRC"/cross-build/$HOST/prefix/licenses/*; do
    [ -e "$d" ] && cp -R "$d" "$S/LICENSES/" || true; done
  printf '%s\nCPython %s for %s, built with CPython Platforms/Android (NDK %s); dependencies from beeware/cpython-android-source-deps\nlibraries: %s\n' \
    "$VERSION" "$PYVER" "$HOST" "$(basename "$NDK")" "$(tr '\n' ' ' < "$S/lib/preload.txt")" > "$S/VERSION"

  NAME=wirelight-python-$VERSION-$ABI.zip
  (cd "$S" && find . -exec touch -t 202601010000 {} + && find . -type f | LC_ALL=C sort | sed 's|^\./||' | zip -qX -9 "$OLDPWD/$OUT/$NAME" -@)
  SHA=$(shasum -a 256 "$OUT/$NAME" | cut -d' ' -f1); SIZE=$(stat -f%z "$OUT/$NAME")
  entries+=("    \"$ABI\": {\"file\": \"$NAME\", \"size\": $SIZE, \"sha256\": \"$SHA\"}")
  echo "$NAME  $SIZE bytes  sha256=$SHA"; cat "$S/lib/preload.txt" | tr '\n' ' '; echo
done
{ echo "{"; echo "  \"version\": \"$VERSION\","; echo "  \"repo\": \"abongcher/wirelight-natives\","; echo "  \"tag\": \"python-$VERSION\","
  echo "  \"assets\": {"; (IFS=$'\n'; echo "${entries[*]}" | sed '$!s/$/,/'); echo "  }"; echo "}"; } > "$OUT/python.json"
cat "$OUT/python.json"
