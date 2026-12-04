%{
#include <stdio.h>
#include <string.h>

int ind[64], isp;                       /* indentation stack */
char brk[64]; int bline[64], bsp;       /* bracket stack */
int line = 1, blocks, ind_err, syn_err, kw, idn, num, str, op;
int first_tok = 1, expect_indent, pending_colon, last_colon;
char opener[16];

#define TOK() (first_tok = last_colon = 0)

void ierr(const char *m, int w) {
    printf("Line %d: IndentationError - %s", line, m);
    if (w >= 0) printf(" (%d spaces)", w);
    printf("\n"); ind_err++;
}
void do_indent(const char *s) {
    int w = 0, deeper;
    for (; *s; s++) w += (*s == '\t') ? 4 : 1;
    deeper = w > ind[isp];
    if (deeper && !expect_indent) ierr("unexpected indent", w);
    if (!deeper && expect_indent) ierr("expected an indented block", -1);
    while (isp > 0 && ind[isp] > w) isp--;
    if (ind[isp] != w) {
        if (!deeper) ierr("inconsistent indentation, matches no outer level", w);
        if (isp < 63) ind[++isp] = w;
    }
    first_tok = 1; expect_indent = 0;
}
void missing_colon(void) {
    printf("Line %d: SyntaxError - missing ':' after '%s'\n", line, opener);
    syn_err++; pending_colon = 0;
}
%}

%option noyywrap
%x INDENT

ID      [A-Za-z_][A-Za-z0-9_]*
DSTR    \"([^"\\\n]|\\.)*
SSTR    '([^'\\\n]|\\.)*

%%
<INDENT>[ \t]*(#.*)?\n      { line++; }
<INDENT>[ \t]+/[^ \t\n#]    { do_indent(yytext); BEGIN(INITIAL); }
<INDENT>[^ \t\n#]           { yyless(0); do_indent(""); BEGIN(INITIAL); }
<INDENT>[ \t]+              ;

if|elif|else|for|while|def|class|try|except|finally|with    {
    kw++;
    if (first_tok && bsp == 0) { pending_colon = 1; strcpy(opener, yytext); }
    TOK(); }
return|import|from|in|not|and|or|is|pass|break|continue|lambda|None|True|False|as|del|global|yield|raise|assert   { kw++; TOK(); }
{ID}                        { idn++; TOK(); }
[0-9]+(\.[0-9]+)?           { num++; TOK(); }
"=="|"!="|"<="|">="|"**"|"//"|"+="|"-="|"*="|"/="|[-+*/%=<>]    { op++; TOK(); }
[,.@;]                      { TOK(); }
":"         { if (bsp == 0 && pending_colon) { pending_colon = 0; blocks++; }
              TOK(); last_colon = (bsp == 0); }
[(\[{]      { if (bsp < 64) { brk[bsp] = yytext[0]; bline[bsp++] = line; } TOK(); }
[)\]}]      { char c = yytext[0], want = (c == ')') ? '(' : (c == ']') ? '[' : '{';
              if (bsp == 0) {
                  printf("Line %d: SyntaxError - unmatched '%c'\n", line, c); syn_err++;
              } else if (brk[--bsp] != want) {
                  printf("Line %d: SyntaxError - mismatched '%c', expected closing for '%c'\n",
                         line, c, brk[bsp]); syn_err++;
              }
              TOK(); }
{DSTR}\"|{SSTR}"'"          { str++; TOK(); }
({DSTR}|{SSTR})\\?/\n       { printf("Line %d: SyntaxError - unterminated string\n", line);
                              syn_err++; TOK(); }
{DSTR}|{SSTR}               { TOK(); }
\n          { if (bsp == 0) {
                  if (pending_colon) missing_colon();
                  expect_indent = last_colon; last_colon = 0; BEGIN(INDENT);
              }
              line++; }
#.*|[ \t\r]+                ;
.           { printf("Line %d: unknown character '%s'\n", line, yytext); syn_err++; }
%%
int main(void) {
    BEGIN(INDENT);
    yylex();
    if (bsp == 0 && pending_colon) missing_colon();
    if (expect_indent || last_colon) ierr("expected an indented block at end of file", -1);
    while (bsp > 0) {
        bsp--; syn_err++;
        printf("Line %d: SyntaxError - '%c' was never closed\n", bline[bsp], brk[bsp]);
    }
    printf("\n===== Python Structure Report =====\n");
    printf("Blocks identified  : %d\n", blocks);
    printf("Indentation errors : %d\n", ind_err);
    printf("Syntax errors      : %d\n", syn_err);
    printf("Tokens: keywords %d, identifiers %d, numbers %d, strings %d, operators %d\n",
           kw, idn, num, str, op);
    return 0;
}
