%{
#include <stdio.h>
#include <string.h>

void check_palindrome(char *s)
{
    int len = strlen(s);
    int flag = 1;
    for (int i = 0; i < len / 2; i++) {
        if (s[i] != s[len - 1 - i]) {
            flag = 0;
            break;
        }
    }
    if (flag)
        printf("%s : Palindrome\n", s);
    else
        printf("%s : Not a Palindrome\n", s);
}
%}

%%
[a-zA-Z0-9]+    { check_palindrome(yytext); }
[ \t\n]+        { /* Ignore whitespace */ }
.               { /* Ignore other characters */ }
%%

int main()
{
    printf("Enter words (press Ctrl+D to end):\n");
    yylex();
    return 0;
}

int yywrap()
{
    return 1;
}
