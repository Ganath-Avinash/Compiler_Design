%{
#include <stdio.h>
#include <string.h>
#include <ctype.h>

typedef struct { char v[50][64]; int n; } List;
List tables, columns, aliases, strs, aggs;
const char *names[] = {"SELECT", "FROM", "WHERE", "GROUP BY", "HAVING", "ORDER BY"};
int has[6], cmp_ops, log_ops, paren, extra_close, semicolon, str_err;
int ctx, prev_ident, expect_alias;   /* ctx: 1 = SELECT list, 2 = FROM, 3 = others */

void add(List *l, const char *s) {
    for (int i = 0; i < l->n; i++) if (!strcmp(l->v[i], s)) return;
    if (l->n < 50) strncpy(l->v[l->n++], s, 63);
}
void clause(int i, int c) { has[i] = 1; ctx = c; prev_ident = expect_alias = 0; }
void show(const char *label, List *l, const char *q) {
    printf("%-21s: %s", label, l->n ? "" : "-");
    for (int i = 0; i < l->n; i++) printf("%s%s%s%s", i ? ", " : "", q, l->v[i], q);
    printf("\n");
}
%}

%option noyywrap case-insensitive

ID      [A-Za-z_][A-Za-z0-9_]*
WS      [ \t\n]+
STR     '[^'\n]*

%%
{STR}"'"        { if (yyleng < 65) { yytext[yyleng - 1] = 0; add(&strs, yytext + 1); }
                  else add(&strs, "");
                  prev_ident = 0; }
{STR}           { printf("Error: unterminated string literal '%s\n", yyleng < 64 ? yytext + 1 : "");
                  str_err++; prev_ident = 0; }
SELECT          { clause(0, 1); }
FROM            { clause(1, 2); }
WHERE           { clause(2, 3); }
GROUP{WS}BY     { clause(3, 3); }
HAVING          { clause(4, 3); }
ORDER{WS}BY     { clause(5, 3); }
COUNT|SUM|AVG|MIN|MAX   { for (char *p = yytext; *p; p++) *p = toupper(*p);
                          add(&aggs, yytext); prev_ident = 0; }
AND|OR|NOT              { log_ops++; prev_ident = 0; }
">="|"<="|"<>"|"!="|"="|"<"|">"    { cmp_ops++; prev_ident = 0; }
AS                      { expect_alias = 1; }
ASC|DESC|DISTINCT|LIKE|IN|BETWEEN|IS|NULL|JOIN|ON   { prev_ident = 0; }
{ID}(\.{ID})?   { if (expect_alias || (prev_ident && (ctx == 1 || ctx == 2))) {
                      add(&aliases, yytext); expect_alias = prev_ident = 0;
                  } else { add(ctx == 2 ? &tables : &columns, yytext); prev_ident = 1; } }
"("             { paren++; prev_ident = 0; }
")"             { if (paren > 0) paren--;
                  else { extra_close++; printf("Error: unmatched ')' found\n"); }
                  prev_ident = 0; }
";"             { semicolon = 1; }
[0-9]+(\.[0-9]+)?|","|"*"    { prev_ident = 0; }
[ \t\r\n]+      ;
.               { printf("Error: unexpected character '%s'\n", yytext); }
%%
int main(void) {
    int errors = 0;
    yylex();
    printf("\n===== SQL Query Analysis Report =====\n");
    printf("Clauses found        :");
    for (int i = 0; i < 6; i++) if (has[i]) printf(" %s", names[i]);
    printf("\n");
    show("Aggregate functions", &aggs, "");
    show("Tables", &tables, "");
    show("Columns", &columns, "");
    show("Aliases", &aliases, "");
    show("String literals", &strs, "'");
    printf("Comparison operators : %d\n", cmp_ops);
    printf("Logical operators    : %d\n", log_ops);
    printf("\nValidation:\n");
    for (int i = 0; i < 2; i++)
        if (!has[i]) { printf("  - Missing mandatory clause: %s\n", names[i]); errors++; }
    if (has[4] && !has[3]) { printf("  - HAVING used without GROUP BY\n"); errors++; }
    if (paren)       { printf("  - %d unmatched '('\n", paren); errors++; }
    if (extra_close) { printf("  - %d unmatched ')'\n", extra_close); errors++; }
    if (str_err)     { printf("  - %d unterminated string literal(s)\n", str_err); errors++; }
    if (!semicolon)  { printf("  - Missing statement terminator ';'\n"); errors++; }
    if (errors) printf("  %d problem(s) found: query is INVALID\n", errors);
    else printf("  Query structure is VALID\n");
    return 0;
}
