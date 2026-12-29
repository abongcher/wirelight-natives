/* list_folder - walk a folder with opendir/readdir and stat */
#include <dirent.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/stat.h>

int main(int argc, char *argv[]) {
    const char *dir = argc > 1 ? argv[1] : getenv("HOME");
    DIR *d = opendir(dir);
    if (!d) { perror(dir); return 1; }
    struct dirent *e;
    long long total = 0;
    while ((e = readdir(d))) {
        if (e->d_name[0] == '.') continue;
        char path[4096];
        struct stat st;
        snprintf(path, sizeof path, "%s/%s", dir, e->d_name);
        if (stat(path, &st) != 0) continue;
        printf("%-30s %s %10lld\n", e->d_name, S_ISDIR(st.st_mode) ? "<dir>" : "     ", (long long)st.st_size);
        total += st.st_size;
    }
    closedir(d);
    printf("%lld bytes in files\n", total);
    return 0;
}
