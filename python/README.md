# Python pack

CPython for Wirelight's console (`pkg install python`, then `python`, `python3`, `run file.py`).

Build (macOS or Linux, Android SDK at `$ANDROID_HOME`):

1. Download `Python-<version>.tar.xz` from python.org and check its SHA-256 against python.org's
   release file list.
2. Build with CPython's own Android tooling (`Platforms/Android` in the source tree):
   `configure-build`, `make-build`, then `configure-host` / `make-host` for
   `aarch64-linux-android` and `x86_64-linux-android`. It fetches OpenSSL, libffi, SQLite, xz,
   bzip2 and zstd prebuilt from beeware/cpython-android-source-deps (SHA-256 checked by the
   script), as the official CPython Android builds do. Wirelight builds with NDK 28 (16 KB pages)
   by setting `ndk_version` in `Platforms/Android/android-env.sh`; on macOS 12 a `realpath`
   stand-in is needed on `PATH`.
3. `PY_SRC=/path/to/Python-<version> python/build_python.sh` repackages each ABI: libpython and the
   libraries it needs (with `lib/preload.txt` giving the load order), `libwlpython.so`
   (`wlpython.c`, Apache-2.0, built against that Python's headers), the standard library as
   `lib/python3X.zip` (tests, IDLE, tkinter, turtle and pydoc data removed; ensurepip kept for pip; `.pyc`
   precompiled), `lib-dynload`, licences, and `dist-python/python.json`.
4. `scripts/sign_manifest.sh dist-python/python.json`.

The app pins each zip's SHA-256 (`python <version> <sha-arm64> <sha-x86_64> python-<version>` in
`wirelight.packs`) and runs the interpreter in its disposable runner process: liblantern
dlopen()s the preload list, then calls `wl_python_main` in `libwlpython.so`. Python's `.pyc`
files are not byte-for-byte reproducible, so a rebuilt zip gets a new SHA-256 and a new pin.
