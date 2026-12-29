/* hash_table - counting words with a small chained hash table.
 * Try:   cat linked_list.c | run hash_table.c */
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define BUCKETS 1024

typedef struct Entry {
    char *word;
    int count;
    struct Entry *next;
} Entry;

static Entry *table[BUCKETS];

static unsigned hash(const char *s) {
    unsigned h = 2166136261u;                    /* FNV-1a */
    while (*s) h = (h ^ (unsigned char)*s++) * 16777619u;
    return h % BUCKETS;
}

static void add(const char *w) {
    unsigned h = hash(w);
    for (Entry *e = table[h]; e; e = e->next)
        if (strcmp(e->word, w) == 0) { e->count++; return; }
    Entry *e = malloc(sizeof *e);
    e->word = strdup(w);
    e->count = 1;
    e->next = table[h];
    table[h] = e;
}

int main(void) {
    char word[64];
    int len = 0, c;
    printf("Type some text, then press ^D (end of input):\n");
    while ((c = getchar()) != EOF) {
        if (isalpha(c) && len < 63) word[len++] = (char)tolower(c);
        else if (len) { word[len] = 0; add(word); len = 0; }
    }
    if (len) { word[len] = 0; add(word); }

    Entry *best[5] = {0};
    for (int i = 0; i < BUCKETS; i++)
        for (Entry *e = table[i]; e; e = e->next)
            for (int k = 0; k < 5; k++)
                if (!best[k] || e->count > best[k]->count) {
                    memmove(&best[k + 1], &best[k], sizeof(Entry *) * (4 - k));
                    best[k] = e;
                    break;
                }
    printf("\nMost common words:\n");
    for (int k = 0; k < 5 && best[k]; k++) printf("  %-12s %d\n", best[k]->word, best[k]->count);
    return 0;
}
