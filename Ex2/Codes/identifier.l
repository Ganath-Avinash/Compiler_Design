%{
#include <stdio.h>
%}

%%
[a-zA-Z_][a-zA-Z0-9_]*    { printf("%s : Valid Identifier\n", yytext); }
[0-9][a-zA-Z0-9_]*         { printf("%s : Invalid Identifier (starts with digit)\n", yytext); }
[ \t\n]+                   { /* Ignore whitespace */ }
[^ \t\n]+                  { printf("%s : Invalid Identifier\n", yytext); }
%%

int main()
{
    printf("Enter identifiers:\n");
    yylex();
    return 0;
}

int yywrap()
{
    return 1;
}
