%{
#include <stdio.h>
%}

%%

"int"|"float"|"char"|"double"|"if"|"else"|"while"|"for"|"return" {
    printf("%s\tKeyword\n", yytext);
}

[a-zA-Z_][a-zA-Z0-9_]* {
    printf("%s\tIdentifier\n", yytext);
}

[0-9]+(\.[0-9]+)? {
    printf("%s\tConstant\n", yytext);
}

"=="|"!="|"<="|">="|"++"|"--"|"+"|"-"|"*"|"/"|"="|"<"|">" {
    printf("%s\tOperator\n", yytext);
}

[(){};,] {
    printf("%s\tSpecial Symbol\n", yytext);
}

[ \t\n]+  ;

. {
    printf("%s\tUnknown Token\n", yytext);
}

%%

int main()
{
    printf("Enter the input program:\n");
    yylex();
    return 0;
}

int yywrap()
{
    return 1;
}
