/* write_read - write a text file, read it back, then append to it */
#include <stdio.h>

int main(void) {
    const char *path = "notes.txt";            /* created in the current folder */
    FILE *f = fopen(path, "w");
    if (!f) { perror(path); return 1; }
    for (int i = 1; i <= 3; i++) fprintf(f, "line %d\n", i);
    fclose(f);

    f = fopen(path, "a");
    fputs("appended line\n", f);
    fclose(f);

    char line[256];
    int n = 0;
    f = fopen(path, "r");
    while (fgets(line, sizeof line, f)) printf("%2d: %s", ++n, line);
    fclose(f);
    printf("Look for %s in the Files tab.\n", path);
    return 0;
}
