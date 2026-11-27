%{
#include <stdio.h>
int alphabets = 0, digits = 0, special = 0;
%}

%%
[a-zA-Z]            { alphabets++; }
[0-9]               { digits++; }
\n                  { return 0; }
.                   { special++; }
%%

int main()
{
    printf("Enter a string:\n");
    yylex();
    printf("Alphabets: %d\nDigits: %d\nSpecial Characters: %d\n", alphabets, digits, special);
    return 0;
}

int yywrap()
{
    return 1;
}
