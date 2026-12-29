/* guess - a number guessing game */
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

int main(void) {
    srand((unsigned)time(NULL));
    int secret = rand() % 100 + 1, guess, tries = 0;
    printf("I am thinking of a number between 1 and 100.\n");
    for (;;) {
        printf("Your guess: ");
        if (scanf("%d", &guess) != 1) { printf("Bye!\n"); return 0; }
        tries++;
        if (guess < secret) printf("\033[33mHigher!\033[0m\n");
        else if (guess > secret) printf("\033[33mLower!\033[0m\n");
        else break;
    }
    printf("\033[32mCorrect! %d tries.\033[0m\n", tries);
    return 0;
}
