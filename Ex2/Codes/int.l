%{
#include <stdio.h>
%}

%%
[0-9]+\.[0-9]+([eE][+-]?[0-9]+)?    { printf("%s : Floating-Point Constant\n", yytext); }
[0-9]+                               { printf("%s : Integer Constant\n", yytext); }
[ \t\n]+                             { /* Ignore whitespace */ }
.                                    { printf("%s : Other\n", yytext); }
%%

int main()
{
    printf("Enter numbers:\n");
    yylex();
    return 0;
}

int yywrap()
{
    return 1;
}
