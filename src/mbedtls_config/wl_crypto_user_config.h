/* Wirelight: additions to TF-PSA-Crypto's default configuration (Mbed TLS 4.x).
 * Wirelight runs several transfers at once (parallel requests, health checks), and since
 * Mbed TLS 4 all crypto goes through the PSA core's shared key store and RNG, so it must be
 * built thread-safe. */
#define MBEDTLS_THREADING_C
#define MBEDTLS_THREADING_PTHREAD
/* No persistent PSA keys are used; don't let the PSA core create key files in the cwd. */
#undef MBEDTLS_PSA_CRYPTO_STORAGE_C
