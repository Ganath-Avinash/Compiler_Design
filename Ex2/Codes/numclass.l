%{
#include <stdio.h>
#include <stdlib.h>
%}

%%
[+-]?[0-9]+\.[0-9]+([eE][+-]?[0-9]+)?    { printf("%s : Floating-Point Number\n", yytext); }
0                                        { printf("%s : Zero\n", yytext); }
\+[0-9]+|[1-9][0-9]*                     { printf("%s : Positive Integer\n", yytext); }
-[1-9][0-9]*                             { printf("%s : Negative Integer\n", yytext); }
[ \t\n]+                                 { /* Ignore whitespace */ }
.                                        { /* Ignore other characters */ }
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
