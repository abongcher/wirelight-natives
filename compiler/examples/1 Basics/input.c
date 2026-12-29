/* input - reading numbers and text from the console */
#include <stdio.h>
#include <string.h>

int main(void) {
    char name[64];
    int age;

    printf("What is your name? ");
    if (!fgets(name, sizeof name, stdin)) return 1;
    name[strcspn(name, "\n")] = '\0';           /* drop the newline */

    printf("How old are you, %s? ", name);
    if (scanf("%d", &age) != 1) {
        printf("That is not a number.\n");
        return 1;
    }
    printf("In ten years you will be %d.\n", age + 10);
    return 0;
}
