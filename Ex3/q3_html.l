%{
#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include <stdarg.h>

char stack[100][16], tag[16], cur_attr[32], attrs[20][32];
int sp, na, attr_pending, has_src, has_href, line = 1;
int h_cnt, p_cnt, a_cnt, img_cnt, errors;

void err(const char *fmt, ...) {
    va_list ap;
    printf("  ERROR (line %d): ", line);
    va_start(ap, fmt); vprintf(fmt, ap); va_end(ap);
    printf("\n"); errors++;
}
void lower(char *s) { for (; *s; s++) *s = tolower((unsigned char)*s); }
int is(const char *t) { return !strcmp(tag, t); }

void flush_attr(void) {
    if (attr_pending) printf("      attribute %s (no value)\n", cur_attr);
    attr_pending = 0;
}
void value(const char *s, int len) {
    for (int i = 0; i < len; i++) if (s[i] == '\n') line++;
}
void finish_open(int self) {
    flush_attr();
    if (tag[0] == 'h' && tag[1] >= '1' && tag[1] <= '6' && !tag[2]) h_cnt++;
    else if (is("p")) p_cnt++;
    else if (is("a")) a_cnt++;
    else if (is("img")) img_cnt++;
    if (is("img") && !has_src) err("<img> is missing mandatory attribute 'src'");
    if (is("a") && !has_href)  err("<a> is missing mandatory attribute 'href'");
    if (self) printf("      (self-closing)\n");
    else if (!(is("img") || is("br") || is("hr") || is("input") || is("meta") || is("link"))
             && sp < 100) strcpy(stack[sp++], tag);          /* push */
}
void close_tag(const char *t) {
    int i = sp - 1;
    printf("CLOSE </%s>\n", t);
    while (i >= 0 && strcmp(stack[i], t)) i--;
    if (i < 0) { err("closing tag </%s> has no matching opening tag", t); return; }
    for (; sp - 1 > i; sp--)                                 /* improper nesting */
        err("improper nesting: <%s> is not closed before </%s>", stack[sp - 1], t);
    sp--;
}
%}

%option noyywrap
%x TAG

TID     [A-Za-z][A-Za-z0-9]*
AID     [A-Za-z_:][A-Za-z0-9_:.-]*
SP      [ \t]*

%%
"<!"[^>]*">"        { /* DOCTYPE or comment: ignored */ }
"</"{TID}{SP}">"    { char t[16]; sscanf(yytext + 2, "%15[A-Za-z0-9]", t); lower(t); close_tag(t); }
"<"{TID}            { snprintf(tag, 16, "%s", yytext + 1); lower(tag);
                      na = attr_pending = has_src = has_href = 0;
                      printf("OPEN  <%s>\n", tag); BEGIN(TAG); }
"<"                 { err("stray '<' in text"); }
\n                  { line++; }
[^<\n]+             ;

<TAG>{AID}          { flush_attr();
                      snprintf(cur_attr, 32, "%s", yytext); lower(cur_attr);
                      for (int i = 0; i < na; i++)
                          if (!strcmp(attrs[i], cur_attr)) {
                              err("duplicate attribute '%s' in <%s>", cur_attr, tag); break; }
                      if (na < 20) strcpy(attrs[na++], cur_attr);
                      attr_pending = 1;
                      if (!strcmp(cur_attr, "src")) has_src = 1;
                      if (!strcmp(cur_attr, "href")) has_href = 1; }
<TAG>\"[^"]*\"|"'"[^']*"'"    { value(yytext, yyleng);
                      printf("      attribute %s = \"%.*s\"\n", cur_attr,
                             yyleng < 257 ? yyleng - 2 : 0, yytext + 1);
                      attr_pending = 0; }
<TAG>\"[^"]*|"'"[^']*         { value(yytext, yyleng); }
<TAG>"="{SP}[^ \t\n>"']+      { err("attribute value must be enclosed in quotes"); }
<TAG>"/>"           { finish_open(1); BEGIN(INITIAL); }
<TAG>">"            { finish_open(0); BEGIN(INITIAL); }
<TAG>"<"            { err("tag <%s> is not closed with '>'", tag); yyless(0); BEGIN(INITIAL); }
<TAG>\n             { line++; }
<TAG>"="|[ \t\r]+   ;
<TAG>.              { err("unexpected character '%s' inside tag", yytext); }
<TAG><<EOF>>        { err("unexpected end of file inside <%s>", tag); BEGIN(INITIAL); return 0; }
%%
int main(void) {
    yylex();
    while (sp > 0) err("missing closing tag </%s>", stack[--sp]);
    printf("\n===== HTML Analysis Summary =====\n");
    printf("Headings : %d   Paragraphs : %d   Links : %d   Images : %d\n",
           h_cnt, p_cnt, a_cnt, img_cnt);
    printf("Errors   : %d\n", errors);
    return 0;
}
