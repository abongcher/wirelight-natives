/* lexer - splits an arithmetic expression into tokens */
#include "lexer.h"
#include <ctype.h>
#include <stdlib.h>

Token next_token(const char **src) {
    const char *p = *src;
    Token t = {TOK_END, 0, 0};
    while (isspace((unsigned char)*p)) p++;
    if (!*p) { *src = p; return t; }
    if (isdigit((unsigned char)*p) || *p == '.') {
        char *end;
        t.kind = TOK_NUM;
        t.value = strtod(p, &end);
        p = end;
    } else if (*p == '(') { t.kind = TOK_LPAREN; p++; }
    else if (*p == ')') { t.kind = TOK_RPAREN; p++; }
    else if (*p == '+' || *p == '-' || *p == '*' || *p == '/' || *p == '^') { t.kind = TOK_OP; t.op = *p++; }
    else { t.kind = TOK_BAD; t.op = *p++; }
    *src = p;
    return t;
}
