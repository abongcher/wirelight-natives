/* main - recursive-descent calculator built from two source files */
#include <math.h>
#include <stdio.h>
#include <string.h>
#include "lexer.h"

static const char *src;
static Token tok;
static int failed;

static void advance(void) { tok = next_token(&src); }
static double expression(void);

static double factor(void) {
    if (tok.kind == TOK_NUM) { double v = tok.value; advance(); return v; }
    if (tok.kind == TOK_OP && tok.op == '-') { advance(); return -factor(); }
    if (tok.kind == TOK_LPAREN) {
        advance();
        double v = expression();
        if (tok.kind != TOK_RPAREN) failed = 1;
        advance();
        return v;
    }
    failed = 1;
    return 0;
}

static double power(void) {
    double base = factor();
    if (tok.kind == TOK_OP && tok.op == '^') { advance(); return pow(base, power()); }
    return base;
}

static double term(void) {
    double v = power();
    while (tok.kind == TOK_OP && (tok.op == '*' || tok.op == '/')) {
        char op = tok.op;
        advance();
        double r = power();
        v = op == '*' ? v * r : v / r;
    }
    return v;
}

static double expression(void) {
    double v = term();
    while (tok.kind == TOK_OP && (tok.op == '+' || tok.op == '-')) {
        char op = tok.op;
        advance();
        double r = term();
        v = op == '+' ? v + r : v - r;
    }
    return v;
}

int main(void) {
    char line[256];
    printf("Enter an expression (empty line to quit):\n");
    while (printf("> "), fflush(stdout), fgets(line, sizeof line, stdin) && line[0] != '\n') {
        src = line;
        failed = 0;
        advance();
        double v = expression();
        if (failed || tok.kind != TOK_END) printf("syntax error\n");
        else printf("= %g\n", v);
    }
    return 0;
}
