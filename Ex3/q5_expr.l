%{
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

typedef struct { char name[16]; int depth, commas, seen; } Frame;
Frame fr[32]; int fsp;                  /* stack of open function calls */
int depth, stmt_no, active, pending_call, after_div;
int ops, assigns, operands, calls, nested, errs, total_errs;
char target[32], pname[16], vars[32][32]; int nvars;

#define CUR (stmt_no + 1)
#define HIT(d) (active = 1, after_div = (d))

void err(const char *fmt, const char *s) {
    printf("  [S%d] ERROR: ", CUR);
    printf(fmt, s);
    printf("\n"); errs++;
}
void mark(void) { if (fsp > 0) fr[fsp - 1].seen = 1; }
void call(const char *name) {
    snprintf(pname, 16, "%s", name); pending_call = 1; calls++;
    if (fsp > 0) nested++;
    mark(); HIT(0);
}
void addvar(const char *s) {
    for (int i = 0; i < nvars; i++) if (!strcmp(vars[i], s)) return;
    if (nvars < 32) snprintf(vars[nvars++], 32, "%s", s);
}
void finish_stmt(void) {
    int score = ops + operands + calls;
    if (depth) err("unmatched '(' : missing ')'", "");
    printf("Statement %d: target = %s\n", CUR, target[0] ? target : "(none)");
    printf("   variables : %s", nvars ? "" : "-");
    for (int i = 0; i < nvars; i++) printf("%s ", vars[i]);
    printf("\n   operators : %d   assignments : %d   operands : %d\n", ops, assigns, operands);
    printf("   function calls : %d   nested calls : %d\n   complexity score = %d (%s)\n",
           calls, nested, score,
           score <= 8 ? "Low" : score <= 16 ? "Medium" : "High");
    total_errs += errs; stmt_no++;
    ops = assigns = operands = calls = nested = errs = 0;
    depth = fsp = nvars = active = pending_call = after_div = target[0] = 0;
}
%}

%option noyywrap
%s RHS

ID      [A-Za-z_][A-Za-z0-9_]*
SP      [ \t]*
NUM     [0-9]+(\.[0-9]+)?

%%
(sqrt|pow|log|sin|cos|tan|max|min|abs|exp)/{SP}"("     { call(yytext); }
{ID}/{SP}"("        { printf("  [S%d] note: '%s' is not a built-in function\n", CUR, yytext);
                      call(yytext); }
{ID}/{SP}"="[^=]    { snprintf(target, 32, "%s", yytext); active = 1; }
{ID}                { operands++; addvar(yytext); mark(); HIT(0); }
{NUM}               { operands++; mark();
                      if (after_div && atof(yytext) == 0.0) err("division by literal zero", "");
                      HIT(0); }
"("                 { depth++; HIT(0);
                      if (pending_call && fsp < 32) {
                          snprintf(fr[fsp].name, 16, "%s", pname);
                          fr[fsp].depth = depth; fr[fsp].commas = fr[fsp].seen = 0; fsp++;
                      }
                      pending_call = 0; }
")"                 { HIT(0);
                      if (depth == 0) err("unmatched ')'", "");
                      else {
                          if (fsp > 0 && fr[fsp - 1].depth == depth) {
                              Frame *f = &fr[--fsp];
                              if (!f->seen)
                                  err(f->commas ? "empty argument in call to %s()"
                                      : "%s() called with empty argument list", f->name);
                              printf("  [S%d] call %s : %d argument(s)",
                                     CUR, f->name, f->commas + f->seen);
                              if (fsp > 0) printf(", nested in %s", fr[fsp - 1].name);
                              printf("\n"); mark();
                          }
                          depth--;
                      } }
","                 { HIT(0);
                      if (fsp > 0 && fr[fsp - 1].depth == depth) {
                          if (!fr[fsp - 1].seen) err("empty argument before ','", "");
                          fr[fsp - 1].commas++; fr[fsp - 1].seen = 0;
                      } }
[-+*/%^]            { ops++; HIT(yytext[0] == '/'); }
"="                 { assigns++; active = 1; BEGIN(RHS); }
";"                 { finish_stmt(); BEGIN(INITIAL); }
[ \t\r\n]+          ;
.                   { err("invalid character '%s'", yytext); }
%%
int main(void) {
    yylex();
    if (active) { err("missing ';' at end of statement", ""); finish_stmt(); }
    printf("\nTotal statements analysed : %d   Errors : %d\n", stmt_no, total_errs);
    return 0;
}
