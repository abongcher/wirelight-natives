/* colors - ANSI escape codes: colours, bold and a progress bar */
#include <stdio.h>
#include <unistd.h>

int main(void) {
    const char *names[] = {"black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"};
    for (int i = 1; i < 8; i++) printf("\033[3%dm%s\033[0m ", i, names[i]);
    printf("\n\033[1mbold\033[0m \033[4munderlined\033[0m \033[7minverse\033[0m\n\n");

    for (int p = 0; p <= 100; p += 5) {
        int filled = p / 5;
        printf("\r[\033[32m");
        for (int i = 0; i < 20; i++) putchar(i < filled ? '#' : ' ');
        printf("\033[0m] %3d%%", p);
        fflush(stdout);
        usleep(80000);
    }
    printf("\nDone!\n");
    return 0;
}
