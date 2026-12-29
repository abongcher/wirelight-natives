/* life - Conway's Game of Life, animated in the console (press Stop to end) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#define W 40
#define H 20

static char grid[H][W], next[H][W];

static int neighbours(int y, int x) {
    int n = 0;
    for (int dy = -1; dy <= 1; dy++)
        for (int dx = -1; dx <= 1; dx++)
            if (dy || dx) n += grid[(y + dy + H) % H][(x + dx + W) % W];
    return n;
}

int main(void) {
    srand((unsigned)time(NULL));
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) grid[y][x] = rand() % 4 == 0;
    for (int gen = 0; gen < 200; gen++) {
        printf("\033[2J\033[HGeneration %d\n", gen);
        for (int y = 0; y < H; y++) {
            for (int x = 0; x < W; x++) fputs(grid[y][x] ? "\033[32m#\033[0m" : ".", stdout);
            putchar('\n');
        }
        fflush(stdout);
        for (int y = 0; y < H; y++)
            for (int x = 0; x < W; x++) {
                int n = neighbours(y, x);
                next[y][x] = n == 3 || (n == 2 && grid[y][x]);
            }
        memcpy(grid, next, sizeof grid);
        usleep(150000);
    }
    return 0;
}
