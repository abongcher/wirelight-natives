/* arguments - command-line arguments and the environment.
 * Run it from the console:   run arguments.c one "two words" 3
 * or use "Run with arguments..." in the editor menu. */
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char *argv[]) {
    printf("Program name: %s\n", argv[0]);
    printf("%d argument(s):\n", argc - 1);
    for (int i = 1; i < argc; i++) printf("  argv[%d] = \"%s\"\n", i, argv[i]);
    printf("HOME is %s\n", getenv("HOME"));
    return 0;
}
