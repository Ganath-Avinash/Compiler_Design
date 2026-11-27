%{
#include <stdio.h>
int vowels = 0, consonants = 0;
%}

%%
[aeiouAEIOU]        { vowels++; }
[a-zA-Z]            { consonants++; }
\n                  { return 0; }
.                   { /* Ignore other characters */ }
%%

int main()
{
    printf("Enter a string:\n");
    yylex();
    printf("Vowels: %d\nConsonants: %d\n", vowels, consonants);
    return 0;
}

int yywrap()
{
    return 1;
}
