#!/bin/bash
# Library packs for programs compiled in Wirelight's C console (roadmap 8): SQLite and Lua as
# shared libraries plus headers and licence, one zip per library and ABI, and a manifest.
# Sources come from the upstream sites and must match the SHA-256 pinned below.
#   dist-packs/wirelight-pack-<name>-<version>-<abi>.zip   lib/lib<name>.so, include/, LICENSE, VERSION
#   dist-packs/packs.json (+ .sig from scripts/sign_manifest.sh dist-packs/packs.json)
set -euo pipefail
cd "$(dirname "$0")/.."
PACKS_TAG=${PACKS_TAG:-packs-1}
SQLITE_VER=3.55.0; SQLITE_ZIP=sqlite-amalgamation-3550000.zip; SQLITE_YEAR=2026
# sqlite.org publishes SHA3-256 d1ae05ff834bde94ce8d795034d3727ea12fae09711b96703539ba580b824214;
SQLITE_SHA=c3408626159420e3096ff78825648787eb92e3e1250ecbae1ea096cfeb1fd782
LUA_VER=5.5.1; LUA_SHA=1c4b4068d67061f2a2231ad2b5422e77acea1487ea9890f6320af614f4373dce

SDK=${ANDROID_HOME:-$HOME/Library/Android/sdk}
NDK=${NDK:-$(ls -d "$SDK"/ndk/* | sort -V | tail -1)}
HOST=$(ls "$NDK/toolchains/llvm/prebuilt" | head -1); BIN="$NDK/toolchains/llvm/prebuilt/$HOST/bin"
ABIS=${ABIS:-"arm64-v8a x86_64"}
SRC=build/packs-src; OUT=dist-packs
mkdir -p "$SRC"; rm -rf "$OUT"; mkdir -p "$OUT"

fetch() { # url file sha
  [ -f "$SRC/$2" ] || curl -fsSL --max-time 300 -o "$SRC/$2" "$1"
  echo "$3  $SRC/$2" | shasum -a 256 -c - >/dev/null || { echo "SHA-256 mismatch for $2" >&2; rm -f "$SRC/$2"; exit 1; }
}
fetch "https://www.sqlite.org/$SQLITE_YEAR/$SQLITE_ZIP" "$SQLITE_ZIP" "$SQLITE_SHA"
fetch "https://www.lua.org/ftp/lua-$LUA_VER.tar.gz" "lua-$LUA_VER.tar.gz" "$LUA_SHA"
rm -rf "$SRC/sqlite" "$SRC/lua"; mkdir -p "$SRC/sqlite"
unzip -qj "$SRC/$SQLITE_ZIP" -d "$SRC/sqlite"
tar -xzf "$SRC/lua-$LUA_VER.tar.gz" -C "$SRC" && mv "$SRC/lua-$LUA_VER" "$SRC/lua"

entries=()
pack() { # name version abi stage
  local name=$1 ver=$2 abi=$3 stage=$4 file="wirelight-pack-$1-$2-$3.zip"
  echo "$ver" > "$stage/VERSION"
  (cd "$stage" && find . -exec touch -t 202601010000 {} + && zip -qrX "$OLDPWD/$OUT/$file" .)
  local sha size; sha=$(shasum -a 256 "$OUT/$file" | cut -d' ' -f1); size=$(stat -f%z "$OUT/$file")
  entries+=("    {\"name\": \"$name\", \"version\": \"$ver\", \"abi\": \"$abi\", \"file\": \"$file\", \"size\": $size, \"sha256\": \"$sha\"}")
  echo "$file  $size bytes  sha256=$sha"
}

for ABI in $ABIS; do
  case $ABI in arm64-v8a) T=aarch64-linux-android26;; x86_64) T=x86_64-linux-android26;; esac
  CC="$BIN/clang --target=$T -O2 -fPIC -fvisibility=default"
  B=build/packs/$ABI; rm -rf "$B"; mkdir -p "$B"

  # SQLite: public domain. Threadsafe, FTS5, JSON (built in), R*Tree, math functions.
  S=$B/sqlite; mkdir -p "$S/lib" "$S/include"
  $CC -shared -o "$S/lib/libsqlite3.so" -Wl,-soname,libsqlite3.so \
    -DSQLITE_THREADSAFE=1 -DSQLITE_ENABLE_FTS5 -DSQLITE_ENABLE_RTREE -DSQLITE_ENABLE_MATH_FUNCTIONS \
    -DSQLITE_DQS=0 -DSQLITE_DEFAULT_MEMSTATUS=0 -DSQLITE_OMIT_LOAD_EXTENSION \
    "$SRC/sqlite/sqlite3.c" -lm
  cp "$SRC/sqlite/sqlite3.h" "$SRC/sqlite/sqlite3ext.h" "$S/include/"
  printf 'SQLite %s\n\nThe author disclaims copyright to this source code. In place of a legal notice,\nhere is a blessing: May you do good and not evil. May you find forgiveness for\nyourself and forgive others. May you share freely, never taking more than you give.\n\nSQLite is in the public domain: https://www.sqlite.org/copyright.html\n' "$SQLITE_VER" > "$S/LICENSE"
  "$BIN/llvm-strip" --strip-unneeded "$S/lib/libsqlite3.so"
  pack sqlite "$SQLITE_VER" "$ABI" "$S"

  # Lua: MIT. Library only (no interpreter binary: Android forbids exec from app storage).
  L=$B/lua; mkdir -p "$L/lib" "$L/include"
  LSRC=$(ls "$SRC"/lua/src/*.c | grep -vE '/(lua|luac)\.c$')
  $CC -shared -o "$L/lib/liblua.so" -Wl,-soname,liblua.so -DLUA_USE_LINUX -std=gnu99 $LSRC -lm -ldl
  cp "$SRC"/lua/src/{lua.h,luaconf.h,lualib.h,lauxlib.h,lua.hpp} "$L/include/"
  sed -n '/^\* Copyright/,/IN THE SOFTWARE\./p' "$SRC/lua/src/lua.h" | sed 's/^\* *//' > "$L/LICENSE"
  [ -s "$L/LICENSE" ] || { echo "Lua licence text not found" >&2; exit 1; }
  "$BIN/llvm-strip" --strip-unneeded "$L/lib/liblua.so"
  pack lua "$LUA_VER" "$ABI" "$L"
done

{ echo "{"; echo "  \"repo\": \"abongcher/wirelight-natives\","; echo "  \"tag\": \"$PACKS_TAG\","; echo "  \"packs\": ["
  (IFS=$'\n'; echo "${entries[*]}" | sed '$!s/$/,/'); echo "  ]"; echo "}"; } > "$OUT/packs.json"
cat "$OUT/packs.json"
