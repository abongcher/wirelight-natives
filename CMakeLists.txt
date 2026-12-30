# Wirelight natives: libcurl.so for Android (curl + Mbed TLS + nghttp2 + libssh2).
# Built per ABI with the NDK toolchain; see scripts/build_release.sh.
cmake_minimum_required(VERSION 3.22)
project(wirelight_natives C)

set(WIRELIGHT_NATIVES_VERSION "8.24.0-4" CACHE STRING "release version (curl version - build number)")
set(SRC ${CMAKE_CURRENT_SOURCE_DIR}/src)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
find_package(Threads REQUIRED)
add_compile_options(-O2 -fvisibility=hidden -w)

# --- Mbed TLS 4.1 LTS + TF-PSA-Crypto (Apache-2.0) -----------------------------
set(MBED ${SRC}/mbedtls)
set(PSA ${MBED}/tf-psa-crypto)
file(GLOB MBEDTLS_SRC ${MBED}/library/*.c ${PSA}/core/*.c ${PSA}/extras/*.c ${PSA}/platform/*.c
     ${PSA}/utilities/*.c ${PSA}/drivers/builtin/src/*.c
     ${PSA}/drivers/everest/library/x25519.c ${PSA}/drivers/everest/library/Hacl_Curve25519_joined.c
     ${PSA}/drivers/p256-m/*.c ${PSA}/drivers/p256-m/p256-m/*.c)
add_library(wl_mbedtls STATIC ${MBEDTLS_SRC})
target_include_directories(wl_mbedtls
    PUBLIC ${MBED}/include ${PSA}/include ${PSA}/drivers/builtin/include
           ${PSA}/drivers/everest/include ${PSA}/drivers/p256-m ${SRC}/mbedtls_config
    PRIVATE ${MBED}/library ${PSA}/core ${PSA}/dispatch ${PSA}/extras ${PSA}/platform
            ${PSA}/utilities ${PSA}/drivers/builtin/src ${PSA}/drivers/everest/include/tf-psa-crypto/private/everest
            ${PSA}/drivers/everest/include/tf-psa-crypto/private/everest/kremlib)
target_compile_definitions(wl_mbedtls PUBLIC TF_PSA_CRYPTO_USER_CONFIG_FILE="wl_crypto_user_config.h")
target_link_libraries(wl_mbedtls PUBLIC Threads::Threads)

# --- nghttp2 (MIT) ------------------------------------------------------------
file(GLOB NGHTTP2_SRC ${SRC}/nghttp2/lib/*.c)
add_library(wl_nghttp2 STATIC ${NGHTTP2_SRC})
target_include_directories(wl_nghttp2 PUBLIC ${SRC}/nghttp2/lib/includes PRIVATE ${SRC}/nghttp2/generated ${SRC}/nghttp2/lib)
target_compile_definitions(wl_nghttp2 PUBLIC NGHTTP2_STATICLIB PRIVATE BUILDING_NGHTTP2 HAVE_CONFIG_H)

# --- libssh2 (BSD-3-Clause), Mbed TLS backend --------------------------------
file(GLOB SSH2_SRC ${SRC}/libssh2/src/*.c)
list(FILTER SSH2_SRC EXCLUDE REGEX "/(agent_win|blowfish|libgcrypt|openssl|os400qc3|wincng)\\.c$")   # mbedtls.c is the backend (compiled directly since libssh2 main dropped crypto.c)
add_library(wl_ssh2 STATIC ${SSH2_SRC})
target_include_directories(wl_ssh2 PUBLIC ${SRC}/libssh2/include PRIVATE ${SRC}/libssh2/generated ${SRC}/libssh2/src)
target_compile_definitions(wl_ssh2 PRIVATE HAVE_CONFIG_H LIBSSH2_HAVE_ZLIB LIBSSH2_MBEDTLS)
target_link_libraries(wl_ssh2 PUBLIC wl_mbedtls z)

# --- libcurl.so: library + command-line tool ---------------------------------
file(GLOB CURL_LIB_SRC ${SRC}/curl/lib/*.c ${SRC}/curl/lib/*/*.c)
file(GLOB CURL_TOOL_SRC ${SRC}/curl/src/*.c ${SRC}/curl/src/toolx/*.c)
list(FILTER CURL_TOOL_SRC EXCLUDE REGEX "/curlinfo\\.c$")
add_library(curl SHARED ${CURL_LIB_SRC} ${CURL_TOOL_SRC} ${SRC}/curl_entry.c)
if(ANDROID_ABI STREQUAL "arm64-v8a")
    set(CURL_OS_NAME "aarch64-linux-android")
elseif(ANDROID_ABI STREQUAL "x86_64")
    set(CURL_OS_NAME "x86_64-linux-android")
else()
    message(FATAL_ERROR "Unsupported ABI ${ANDROID_ABI}")
endif()
target_include_directories(curl PRIVATE ${SRC}/curl/generated ${SRC}/curl/include ${SRC}/curl/lib ${SRC}/curl/src)
target_compile_definitions(curl PRIVATE HAVE_CONFIG_H CURL_OS="${CURL_OS_NAME}"
    WIRELIGHT_NATIVES_VERSION="${WIRELIGHT_NATIVES_VERSION}")
set_source_files_properties(${CURL_LIB_SRC} PROPERTIES COMPILE_DEFINITIONS "BUILDING_LIBCURL;CURL_HIDDEN_SYMBOLS")
set_source_files_properties(${CURL_TOOL_SRC} PROPERTIES COMPILE_DEFINITIONS "USE_MANUAL;main=curl_tool_main_impl")
target_link_libraries(curl PRIVATE wl_nghttp2 wl_ssh2 wl_mbedtls z log)
# 16 KB page alignment (Android 15+ devices with 16 KB pages, Google Play requirement)
target_link_options(curl PRIVATE "-Wl,-z,max-page-size=16384" "-Wl,--build-id=sha1")
