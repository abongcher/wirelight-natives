/* primes - the sieve of Eratosthenes, timed */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

int main(int argc, char *argv[]) {
    int limit = argc > 1 ? atoi(argv[1]) : 1000000;
    char *composite = calloc((size_t)limit + 1, 1);
    clock_t start = clock();

    for (long i = 2; i * i <= limit; i++)
        if (!composite[i])
            for (long j = i * i; j <= limit; j += i) composite[j] = 1;

    int count = 0, last = 0;
    for (int i = 2; i <= limit; i++) if (!composite[i]) { count++; last = i; }
    double ms = (double)(clock() - start) * 1000.0 / CLOCKS_PER_SEC;

    printf("%d primes up to %d (largest: %d), found in %.1f ms\n", count, limit, last, ms);
    free(composite);
    return 0;
}
