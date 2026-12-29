/* sorting - insertion sort vs. quicksort on random data */
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

static void insertion_sort(int *a, int n) {
    for (int i = 1; i < n; i++) {
        int v = a[i], j = i - 1;
        while (j >= 0 && a[j] > v) { a[j + 1] = a[j]; j--; }
        a[j + 1] = v;
    }
}

static void quick_sort(int *a, int lo, int hi) {
    while (lo < hi) {
        int pivot = a[(lo + hi) / 2], i = lo, j = hi;
        while (i <= j) {
            while (a[i] < pivot) i++;
            while (a[j] > pivot) j--;
            if (i <= j) { int t = a[i]; a[i] = a[j]; a[j] = t; i++; j--; }
        }
        if (j - lo < hi - i) { quick_sort(a, lo, j); lo = i; }   /* recurse on the smaller half */
        else { quick_sort(a, i, hi); hi = j; }
    }
}

static int sorted(const int *a, int n) {
    for (int i = 1; i < n; i++) if (a[i - 1] > a[i]) return 0;
    return 1;
}

int main(void) {
    int n = 20000;
    int *a = malloc(sizeof(int) * n), *b = malloc(sizeof(int) * n);
    srand((unsigned)time(NULL));
    for (int i = 0; i < n; i++) a[i] = b[i] = rand() % 100000;

    clock_t t = clock();
    insertion_sort(a, n);
    printf("insertion sort: %6.1f ms  %s\n", (clock() - t) * 1000.0 / CLOCKS_PER_SEC, sorted(a, n) ? "ok" : "WRONG");

    t = clock();
    quick_sort(b, 0, n - 1);
    printf("quicksort:      %6.1f ms  %s\n", (clock() - t) * 1000.0 / CLOCKS_PER_SEC, sorted(b, n) ? "ok" : "WRONG");
    free(a);
    free(b);
    return 0;
}
