/* pointers - addresses, dereferencing and passing by reference */
#include <stdio.h>

static void swap(int *a, int *b) {
    int t = *a;
    *a = *b;
    *b = t;
}

int main(void) {
    int x = 3, y = 7;
    int *p = &x;

    printf("x = %d, stored at %p\n", x, (void *)&x);
    printf("p points to %p and *p = %d\n", (void *)p, *p);

    *p = 42;                       /* writes through the pointer */
    printf("after *p = 42, x = %d\n", x);

    swap(&x, &y);
    printf("after swap: x = %d, y = %d\n", x, y);

    int numbers[] = {10, 20, 30};
    for (int *q = numbers; q < numbers + 3; q++) printf("%d ", *q);
    printf("\n");
    return 0;
}
