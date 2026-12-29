/* recursion - Towers of Hanoi and a memoised Fibonacci */
#include <stdio.h>

static long long memo[93];

static long long fib(int n) {
    if (n < 2) return n;
    if (memo[n]) return memo[n];
    return memo[n] = fib(n - 1) + fib(n - 2);
}

static int moves;

static void hanoi(int n, char from, char to, char via) {
    if (n == 0) return;
    hanoi(n - 1, from, via, to);
    if (n <= 3 && moves < 7) printf("  move disk %d from %c to %c\n", n, from, to);
    moves++;
    hanoi(n - 1, via, to, from);
}

int main(void) {
    printf("Fibonacci: ");
    for (int i = 0; i <= 15; i++) printf("%lld ", fib(i));
    printf("\nfib(90) = %lld\n\n", fib(90));

    printf("Towers of Hanoi with 3 disks:\n");
    hanoi(3, 'A', 'C', 'B');
    moves = 0;
    hanoi(20, 'A', 'C', 'B');
    printf("20 disks need %d moves (2^20 - 1).\n", moves);
    return 0;
}
