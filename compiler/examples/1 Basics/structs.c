/* structs - grouping data, arrays of structs, sorting with qsort */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    char name[32];
    int score;
} Player;

static int by_score_desc(const void *a, const void *b) {
    return ((const Player *)b)->score - ((const Player *)a)->score;
}

int main(void) {
    Player team[] = {{"Ana", 82}, {"Bo", 95}, {"Chen", 77}, {"Dara", 88}};
    size_t n = sizeof team / sizeof team[0];

    qsort(team, n, sizeof(Player), by_score_desc);
    printf("%-6s %s\n", "Name", "Score");
    for (size_t i = 0; i < n; i++) printf("%-6s %5d\n", team[i].name, team[i].score);
    return 0;
}
