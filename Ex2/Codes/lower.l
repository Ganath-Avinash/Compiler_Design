%{
#include <stdio.h>
int upper = 0, lower = 0;
%}

%%
[A-Z]               { upper++; }
[a-z]               { lower++; }
\n                  { return 0; }
.                   { /* Ignore other characters */ }
%%

int main()
{
    printf("Enter a string:\n");
    yylex();
    printf("Uppercase letters: %d\nLowercase letters: %d\n", upper, lower);
    return 0;
}

int yywrap()
{
    return 1;
}
