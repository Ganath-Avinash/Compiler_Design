%{
#include <stdio.h>
%}

%%
"&&"|"||"|"!"                           { printf("%s : Logical Operator\n", yytext); }
"<="|">="|"=="|"!="|"<"|">"            { printf("%s : Relational Operator\n", yytext); }
"+="|"-="|"*="|"/="|"%="|"="            { printf("%s : Assignment Operator\n", yytext); }
"++"|"--"|"+"|"-"|"*"|"/"|"%"           { printf("%s : Arithmetic Operator\n", yytext); }
[ \t\n]+                                { /* Ignore whitespace */ }
.                                       { /* Ignore other symbols */ }
%%

int main()
{
    printf("Enter a C statement:\n");
    yylex();
    return 0;
}

int yywrap()
{
    return 1;
}
