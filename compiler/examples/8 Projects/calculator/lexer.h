#ifndef LEXER_H
#define LEXER_H

typedef enum { TOK_NUM, TOK_OP, TOK_LPAREN, TOK_RPAREN, TOK_END, TOK_BAD } TokKind;

typedef struct {
    TokKind kind;
    double value;
    char op;
} Token;

/* Returns the next token from *src and advances it. */
Token next_token(const char **src);

#endif
