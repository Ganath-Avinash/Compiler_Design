%{
#include <stdio.h>
int single_line = 0, multi_line = 0;
%}

%%
"//".*                  { single_line++; printf("Single-line comment: %s\n", yytext); }
"/*"([^*]|\*+[^*/])*\*+"/"    { multi_line++; printf("Multi-line comment: %s\n", yytext); }
.|\n                    { /* Ignore non-comment code */ }
%%

int main()
{
    printf("Enter C code (press Ctrl+D to end):\n");
    yylex();
    printf("Single-line comments: %d\nMulti-line comments: %d\n", single_line, multi_line);
    return 0;
}

int yywrap()
{
    return 1;
}
